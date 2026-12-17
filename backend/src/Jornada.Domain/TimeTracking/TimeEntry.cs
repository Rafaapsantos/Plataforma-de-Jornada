namespace Jornada.Domain.TimeTracking;

public class TimeEntry
{
    public Guid Id { get; init; } = Guid.CreateVersion7();
    public required Guid ShiftId { get; init; }
    public required Guid UserId { get; init; }
    public required TimeEntryType Type { get; init; }
    public required DateTime OccurredAtUtc { get; init; }

    public required string TimeZoneId { get; init; }

    public string? Note { get; init; }
    public TimeEntryOrigin Origin { get; init; } = TimeEntryOrigin.Regular;

    public Guid? ReplacedById { get; set; }
}
