namespace Jornada.Domain.TimeTracking;

public class Shift
{
    public static readonly TimeSpan LongShiftLimit = TimeSpan.FromHours(16);

    private Shift() { }

    public Guid Id { get; private set; } = Guid.CreateVersion7();
    public Guid UserId { get; private set; }

    public DateOnly WorkDate { get; private set; }

    public DateTime StartedAtUtc { get; private set; }
    public DateTime? EndedAtUtc { get; private set; }
    public ShiftState State { get; private set; }
    public DateTime? LongShiftConfirmedAtUtc { get; private set; }

    public int Version { get; private set; }

    public List<TimeEntry> Entries { get; private set; } = [];

    public bool IsOpen => State is ShiftState.Working or ShiftState.OnBreak;

    public bool NeedsConfirmation(DateTime nowUtc) =>
        IsOpen && nowUtc - (LongShiftConfirmedAtUtc ?? StartedAtUtc) > LongShiftLimit;

    public IReadOnlyList<TimeEntryType> AllowedActions => State switch
    {
        ShiftState.Working => [TimeEntryType.BreakStart, TimeEntryType.ClockOut],
        ShiftState.OnBreak => [TimeEntryType.BreakEnd],
        _ => []
    };

    public static Shift Start(Guid userId, DateTime nowUtc, TimeZoneInfo zone, string? note = null)
    {
        var shift = new Shift
        {
            UserId = userId,
            StartedAtUtc = nowUtc,
            WorkDate = DateOnly.FromDateTime(TimeZoneInfo.ConvertTimeFromUtc(nowUtc, zone)),
            State = ShiftState.Working
        };
        shift.AddEntry(TimeEntryType.ClockIn, nowUtc, zone.Id, note);
        return shift;
    }

    public void Register(TimeEntryType type, DateTime nowUtc, string timeZoneId, string? note = null)
    {
        EnsureConfirmed(nowUtc);

        if (!AllowedActions.Contains(type))
            throw new JourneyRuleException(JourneyError.InvalidSequence);

        State = type switch
        {
            TimeEntryType.BreakStart => ShiftState.OnBreak,
            TimeEntryType.BreakEnd => ShiftState.Working,
            _ => ShiftState.Closed
        };
        if (State == ShiftState.Closed)
            EndedAtUtc = nowUtc;

        AddEntry(type, nowUtc, timeZoneId, note);
        Version++;
    }

    public void ConfirmStillWorking(DateTime nowUtc)
    {
        if (!NeedsConfirmation(nowUtc))
            throw new JourneyRuleException(JourneyError.ConfirmationNotNeeded);

        LongShiftConfirmedAtUtc = nowUtc;
        Version++;
    }

    public void MarkIncomplete(DateTime nowUtc)
    {
        if (!NeedsConfirmation(nowUtc))
            throw new JourneyRuleException(JourneyError.ConfirmationNotNeeded);

        State = ShiftState.Incomplete;
        Version++;
    }

    public TimeSpan Worked(DateTime nowUtc)
    {
        if (State == ShiftState.Incomplete)
            return TimeSpan.Zero;

        var total = TimeSpan.Zero;
        DateTime? workingSince = null;

        foreach (var entry in Entries.Where(e => e.ReplacedById is null).OrderBy(e => e.OccurredAtUtc))
        {
            if (entry.Type is TimeEntryType.ClockIn or TimeEntryType.BreakEnd)
            {
                workingSince = entry.OccurredAtUtc;
            }
            else if (workingSince is { } start)
            {
                total += entry.OccurredAtUtc - start;
                workingSince = null;
            }
        }

        if (State == ShiftState.Working && workingSince is { } open)
            total += nowUtc - open;

        return total;
    }

    public TimeEntry ApplyAdjustment(
        Guid? replacesId, TimeEntryType type, DateTime atUtc, string timeZoneId, DateTime nowUtc)
    {
        var replaced = CheckAdjustment(replacesId, type, atUtc, nowUtc, out var sequence);

        var entry = new TimeEntry
        {
            ShiftId = Id,
            UserId = UserId,
            Type = type,
            OccurredAtUtc = atUtc,
            TimeZoneId = timeZoneId,
            Origin = TimeEntryOrigin.Adjustment
        };
        if (replaced is not null)
            replaced.ReplacedById = entry.Id;
        Entries.Add(entry);

        var last = sequence[^1];
        StartedAtUtc = sequence[0].At;
        EndedAtUtc = last.Type == TimeEntryType.ClockOut ? last.At : null;
        if (type == TimeEntryType.ClockIn)
            WorkDate = DateOnly.FromDateTime(
                TimeZoneInfo.ConvertTimeFromUtc(atUtc, TimeZoneInfo.FindSystemTimeZoneById(timeZoneId)));

        if (last.Type == TimeEntryType.ClockOut)
            State = ShiftState.Closed;
        else if (State != ShiftState.Incomplete)
            State = last.Type == TimeEntryType.BreakStart ? ShiftState.OnBreak : ShiftState.Working;

        Version++;
        return entry;
    }

    public TimeEntry? CheckAdjustment(
        Guid? replacesId, TimeEntryType type, DateTime atUtc, DateTime nowUtc,
        out List<(TimeEntryType Type, DateTime At)> sequence)
    {
        if (atUtc > nowUtc)
            throw new JourneyRuleException(JourneyError.InvalidAdjustment);

        var active = Entries.Where(e => e.ReplacedById is null).ToList();
        TimeEntry? replaced = null;
        if (replacesId is { } id)
        {
            replaced = active.SingleOrDefault(e => e.Id == id)
                ?? throw new JourneyRuleException(JourneyError.InvalidAdjustment);
            if (replaced.Type != type)
                throw new JourneyRuleException(JourneyError.InvalidAdjustment);
        }

        sequence = active.Where(e => e != replaced)
            .Select(e => (Type: e.Type, At: e.OccurredAtUtc))
            .Append((Type: type, At: atUtc))
            .OrderBy(e => e.At)
            .ToList();

        var expected = TimeEntryType.ClockIn;
        var finished = false;
        for (var i = 0; i < sequence.Count; i++)
        {
            var (t, at) = sequence[i];
            var inOrder = i == 0 || at > sequence[i - 1].At;
            var allowed = expected switch
            {
                TimeEntryType.ClockIn => t == TimeEntryType.ClockIn,
                TimeEntryType.BreakStart => t is TimeEntryType.BreakStart or TimeEntryType.ClockOut,
                _ => t == TimeEntryType.BreakEnd
            };
            if (finished || !inOrder || !allowed)
                throw new JourneyRuleException(JourneyError.InvalidAdjustment);

            expected = t switch
            {
                TimeEntryType.ClockIn or TimeEntryType.BreakEnd => TimeEntryType.BreakStart,
                TimeEntryType.BreakStart => TimeEntryType.BreakEnd,
                _ => expected
            };
            finished = t == TimeEntryType.ClockOut;
        }

        if (State == ShiftState.Closed && !finished)
            throw new JourneyRuleException(JourneyError.InvalidAdjustment);

        return replaced;
    }

    private void EnsureConfirmed(DateTime nowUtc)
    {
        if (NeedsConfirmation(nowUtc))
            throw new JourneyRuleException(JourneyError.LongShiftConfirmationRequired);
    }

    private void AddEntry(TimeEntryType type, DateTime nowUtc, string timeZoneId, string? note) =>
        Entries.Add(new TimeEntry
        {
            ShiftId = Id,
            UserId = UserId,
            Type = type,
            OccurredAtUtc = nowUtc,
            TimeZoneId = timeZoneId,
            Note = note
        });
}
