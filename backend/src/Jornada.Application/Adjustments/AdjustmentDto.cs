using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;

namespace Jornada.Application.Adjustments;

public record AdjustmentDto(
    Guid Id,
    Guid UserId,
    string UserName,
    Guid ShiftId,
    DateOnly WorkDate,
    Guid? TimeEntryId,
    TimeEntryType Type,
    DateTime? CurrentAtUtc,
    string? CurrentTimeZoneId,
    DateTime RequestedAtUtc,
    string TimeZoneId,
    string Reason,
    AdjustmentStatus Status,
    DateTime CreatedAtUtc,
    string? DecidedByName,
    DateTime? DecidedAtUtc);
