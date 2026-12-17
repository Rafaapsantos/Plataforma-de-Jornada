using Jornada.Domain.TimeTracking;

namespace Jornada.Domain.Adjustments;

public class AdjustmentRequest
{
    public Guid Id { get; init; } = Guid.CreateVersion7();
    public required Guid UserId { get; init; }

    public required Guid ShiftId { get; init; }

    public Guid? TimeEntryId { get; init; }

    public required TimeEntryType Type { get; init; }
    public required DateTime RequestedAtUtc { get; init; }
    public required string TimeZoneId { get; init; }
    public required string Reason { get; init; }
    public required DateTime CreatedAtUtc { get; init; }

    public AdjustmentStatus Status { get; set; } = AdjustmentStatus.Pending;
    public Guid? DecidedById { get; set; }
    public DateTime? DecidedAtUtc { get; set; }
}
