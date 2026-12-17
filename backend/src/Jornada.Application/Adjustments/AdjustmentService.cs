using Jornada.Application.TimeTracking;
using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;

namespace Jornada.Application.Adjustments;

public class AdjustmentService(
    IShiftRepository shifts,
    IAdjustmentRepository adjustments,
    IUserDirectory users,
    TimeTrackingService tracking,
    TimeProvider clock)
{
    public const int MaxPageSize = 200;

    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    public async Task<AdjustmentDto> RequestAsync(
        Guid userId, Guid shiftId, Guid? entryId, TimeEntryType type,
        DateTime requestedAtUtc, string timeZoneId, string reason)
    {
        if (!TimeZoneInfo.TryFindSystemTimeZoneById(timeZoneId, out var zone) || !zone.HasIanaId)
            throw new JourneyRuleException(JourneyError.InvalidTimeZone);

        reason = reason.Trim();
        if (reason.Length < 5)
            throw new JourneyRuleException(JourneyError.InvalidAdjustment);

        var me = await users.FindAsync(userId) ?? throw new JourneyRuleException(JourneyError.InvalidSession);
        if (me.ManagerId is null)
            throw new JourneyRuleException(JourneyError.NoApprover);

        var shift = await shifts.GetAsync(shiftId);
        if (shift is null || shift.UserId != userId)
            throw new JourneyRuleException(JourneyError.AdjustmentNotFound);

        var original = entryId is { } id
            ? shift.Entries.SingleOrDefault(e => e.Id == id && e.ReplacedById is null)
                ?? throw new JourneyRuleException(JourneyError.InvalidAdjustment)
            : null;
        var effectiveType = original?.Type ?? type;

        var now = Now;
        shift.CheckAdjustment(entryId, effectiveType, requestedAtUtc, now, out var sequence);
        await EnsureNoOverlapAsync(shift, sequence, now);

        if (await adjustments.HasPendingAsync(shiftId, entryId, effectiveType))
            throw new JourneyRuleException(JourneyError.DuplicateAdjustment);

        var request = new AdjustmentRequest
        {
            UserId = userId,
            ShiftId = shiftId,
            TimeEntryId = entryId,
            Type = effectiveType,
            RequestedAtUtc = requestedAtUtc,
            TimeZoneId = zone.Id,
            Reason = reason,
            CreatedAtUtc = Now
        };
        adjustments.Add(request);
        await adjustments.SaveAsync();

        return (await ToDtosAsync([request]))[0];
    }

    public async Task<IReadOnlyList<AdjustmentDto>> ListMineAsync(
        Guid userId, AdjustmentStatus? status, int page = 1, int pageSize = MaxPageSize) =>
        await ToDtosAsync(await adjustments.ListAsync([userId], status, page, pageSize));

    public async Task<IReadOnlyList<AdjustmentDto>> ListForReviewAsync(
        Guid managerId, AdjustmentStatus? status, int page = 1, int pageSize = MaxPageSize)
    {
        var reports = await users.ReportsOfAsync(managerId);
        var ids = reports.Select(r => r.Id).ToList();
        return await ToDtosAsync(await adjustments.ListAsync(ids, status, page, pageSize));
    }

    public async Task<AdjustmentDto> DecideAsync(Guid deciderId, Guid adjustmentId, bool approve)
    {
        var request = await adjustments.GetAsync(adjustmentId)
            ?? throw new JourneyRuleException(JourneyError.AdjustmentNotFound);

        var author = await users.FindAsync(request.UserId);
        if (author?.ManagerId != deciderId || request.UserId == deciderId)
            throw new JourneyRuleException(JourneyError.AdjustmentNotAllowed);

        if (request.Status != AdjustmentStatus.Pending)
            throw new JourneyRuleException(JourneyError.AdjustmentAlreadyDecided);

        var now = Now;
        if (approve)
        {
            var shift = await shifts.GetAsync(request.ShiftId)
                ?? throw new JourneyRuleException(JourneyError.AdjustmentNotFound);
            shift.CheckAdjustment(request.TimeEntryId, request.Type, request.RequestedAtUtc, now, out var sequence);
            await EnsureNoOverlapAsync(shift, sequence, now);
            shift.ApplyAdjustment(request.TimeEntryId, request.Type, request.RequestedAtUtc, request.TimeZoneId, now);
        }

        request.Status = approve ? AdjustmentStatus.Approved : AdjustmentStatus.Rejected;
        request.DecidedById = deciderId;
        request.DecidedAtUtc = now;
        await adjustments.SaveAsync();

        return (await ToDtosAsync([request]))[0];
    }

    public async Task<IReadOnlyList<TeamMemberDto>> TeamTodayAsync(Guid managerId)
    {
        var reports = await users.ReportsOfAsync(managerId);
        var pending = await adjustments.CountPendingAsync(reports.Select(r => r.Id).ToList());
        var todays = await tracking.GetTodayForAsync(reports.ToDictionary(r => r.Id, r => r.TimeZoneId));

        var result = new List<TeamMemberDto>();
        foreach (var person in reports.OrderBy(r => r.Name))
        {
            var today = todays[person.Id];
            var last = today.Shifts.SelectMany(s => s.Entries).MaxBy(e => e.OccurredAtUtc);
            result.Add(new TeamMemberDto(
                person.Id, person.Name, person.TimeZoneId,
                today.CurrentState, today.WorkedSeconds,
                last?.Type, last?.OccurredAtUtc, last?.TimeZoneId,
                today.Shifts.Any(s => s.IsLongShift && s.State is ShiftState.Working or ShiftState.OnBreak),
                pending.GetValueOrDefault(person.Id)));
        }

        return result;
    }

    private async Task EnsureNoOverlapAsync(
        Shift shift, List<(TimeEntryType Type, DateTime At)> sequence, DateTime now)
    {
        var start = sequence[0].At;
        var last = sequence[^1];
        var end = last.Type != TimeEntryType.ClockOut && shift.State != ShiftState.Incomplete ? now : last.At;

        var others = await shifts.ListOverlapCandidatesAsync(shift.UserId, shift.Id, start, end);
        if (others.Any(other => other.StartedAtUtc < end && EndOf(other, now) > start))
            throw new JourneyRuleException(JourneyError.InvalidAdjustment);
    }

    private static DateTime EndOf(Shift shift, DateTime now) =>
        shift.EndedAtUtc ?? (shift.IsOpen
            ? now
            : shift.Entries.Where(e => e.ReplacedById is null).Max(e => e.OccurredAtUtc));

    private async Task<IReadOnlyList<AdjustmentDto>> ToDtosAsync(IReadOnlyList<AdjustmentRequest> list)
    {
        if (list.Count == 0)
            return [];

        var people = await users.FindManyAsync(
            list.Select(a => a.UserId).Concat(list.Where(a => a.DecidedById is not null).Select(a => a.DecidedById!.Value)));
        var shiftsById = (await shifts.ListByIdsAsync(list.Select(a => a.ShiftId).Distinct().ToList()))
            .ToDictionary(s => s.Id);

        return list.OrderByDescending(a => a.CreatedAtUtc).Select(a =>
        {
            shiftsById.TryGetValue(a.ShiftId, out var shift);
            var current = a.TimeEntryId is { } id ? shift?.Entries.SingleOrDefault(e => e.Id == id) : null;
            return new AdjustmentDto(
                a.Id, a.UserId, people.GetValueOrDefault(a.UserId)?.Name ?? "",
                a.ShiftId, shift?.WorkDate ?? default, a.TimeEntryId, a.Type,
                current?.OccurredAtUtc, current?.TimeZoneId,
                a.RequestedAtUtc, a.TimeZoneId, a.Reason, a.Status, a.CreatedAtUtc,
                a.DecidedById is { } d ? people.GetValueOrDefault(d)?.Name : null,
                a.DecidedAtUtc);
        }).ToList();
    }
}
