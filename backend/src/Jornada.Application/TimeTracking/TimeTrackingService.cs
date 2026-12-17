using Jornada.Domain.TimeTracking;

namespace Jornada.Application.TimeTracking;

public class TimeTrackingService(IShiftRepository shifts, TimeProvider clock)
{
    private const int MaxPeriodDays = 93;

    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    public async Task<TodayDto> RegisterAsync(Guid userId, TimeEntryType type, string timeZoneId, string? note)
    {
        var zone = FindZone(timeZoneId);
        var open = await shifts.GetOpenAsync(userId);
        var now = Now;

        if (type == TimeEntryType.ClockIn)
        {
            if (open is not null)
                throw new JourneyRuleException(open.NeedsConfirmation(now)
                    ? JourneyError.LongShiftConfirmationRequired
                    : JourneyError.InvalidSequence);

            shifts.Add(Shift.Start(userId, now, zone, note));
        }
        else
        {
            if (open is null)
                throw new JourneyRuleException(JourneyError.InvalidSequence);

            open.Register(type, now, zone.Id, note);
        }

        await shifts.SaveAsync();
        return await GetTodayAsync(userId, zone.Id);
    }

    public async Task<TodayDto> GetTodayAsync(Guid userId, string timeZoneId)
    {
        var zone = FindZone(timeZoneId);
        var now = Now;
        var today = LocalDate(now, zone);
        var open = await shifts.GetOpenAsync(userId);
        var list = (await shifts.ListAsync(userId, today, today)).ToList();

        if (open is not null && list.All(s => s.Id != open.Id))
            list.Insert(0, open);

        return BuildToday(open, list, now);
    }

    public async Task<IReadOnlyDictionary<Guid, TodayDto>> GetTodayForAsync(
        IReadOnlyDictionary<Guid, string> timeZoneByUser)
    {
        if (timeZoneByUser.Count == 0)
            return new Dictionary<Guid, TodayDto>();

        var now = Now;
        var days = timeZoneByUser.ToDictionary(p => p.Key, p => LocalDate(now, FindZone(p.Value)));
        var all = await shifts.ListForTeamAsync(days.Keys.ToList(), days.Values.Min(), days.Values.Max());

        return days.ToDictionary(day => day.Key, day =>
        {
            var list = all.Where(s => s.UserId == day.Key && (s.IsOpen || s.WorkDate == day.Value)).ToList();
            return BuildToday(list.SingleOrDefault(s => s.IsOpen), list, now);
        });
    }

    private static DateOnly LocalDate(DateTime utc, TimeZoneInfo zone) =>
        DateOnly.FromDateTime(TimeZoneInfo.ConvertTimeFromUtc(utc, zone));

    private static TodayDto BuildToday(Shift? open, List<Shift> list, DateTime now)
    {
        IReadOnlyList<TimeEntryType> actions = open is null ? [TimeEntryType.ClockIn] : open.AllowedActions;
        var needsConfirmation = open?.NeedsConfirmation(now) ?? false;

        return new TodayDto(
            open?.State,
            needsConfirmation ? [] : actions,
            needsConfirmation,
            list.Sum(s => (long)s.Worked(now).TotalSeconds),
            list.Select(s => ToDto(s, now)).ToList());
    }

    public async Task<IReadOnlyList<ShiftDto>> GetHistoryAsync(Guid userId, DateOnly from, DateOnly to)
    {
        if (to < from || to.DayNumber - from.DayNumber >= MaxPeriodDays)
            throw new JourneyRuleException(JourneyError.InvalidPeriod);

        var now = Now;
        return (await shifts.ListAsync(userId, from, to)).Select(s => ToDto(s, now)).ToList();
    }

    public Task<TodayDto> ConfirmStillWorkingAsync(Guid userId, string timeZoneId) =>
        ResolveLongShiftAsync(userId, timeZoneId, (shift, now) => shift.ConfirmStillWorking(now));

    public Task<TodayDto> MarkForgottenAsync(Guid userId, string timeZoneId) =>
        ResolveLongShiftAsync(userId, timeZoneId, (shift, now) => shift.MarkIncomplete(now));

    private async Task<TodayDto> ResolveLongShiftAsync(Guid userId, string timeZoneId, Action<Shift, DateTime> resolve)
    {
        var zone = FindZone(timeZoneId);
        var open = await shifts.GetOpenAsync(userId)
            ?? throw new JourneyRuleException(JourneyError.ConfirmationNotNeeded);

        resolve(open, Now);
        await shifts.SaveAsync();
        return await GetTodayAsync(userId, zone.Id);
    }

    private static TimeZoneInfo FindZone(string id) =>
        TimeZoneInfo.TryFindSystemTimeZoneById(id, out var zone) && zone.HasIanaId
            ? zone
            : throw new JourneyRuleException(JourneyError.InvalidTimeZone);

    private static ShiftDto ToDto(Shift shift, DateTime now) => new(
        shift.Id,
        shift.WorkDate,
        shift.State,
        shift.StartedAtUtc,
        shift.EndedAtUtc,
        (long)shift.Worked(now).TotalSeconds,
        shift.LongShiftConfirmedAtUtc is not null ||
            (shift.EndedAtUtc ?? now) - shift.StartedAtUtc > Shift.LongShiftLimit && shift.State != ShiftState.Incomplete,
        shift.Entries
            .Where(e => e.ReplacedById is null)
            .OrderBy(e => e.OccurredAtUtc)
            .Select(e => new TimeEntryDto(e.Id, e.Type, e.OccurredAtUtc, e.TimeZoneId, e.Note))
            .ToList());
}
