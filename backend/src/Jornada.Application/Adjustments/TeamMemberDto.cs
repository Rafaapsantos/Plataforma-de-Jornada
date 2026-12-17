using Jornada.Domain.TimeTracking;

namespace Jornada.Application.Adjustments;

public record TeamMemberDto(
    Guid UserId,
    string Name,
    string TimeZoneId,
    ShiftState? CurrentState,
    long WorkedSeconds,
    TimeEntryType? LastType,
    DateTime? LastAtUtc,
    string? LastTimeZoneId,
    bool IsLongShift,
    int PendingAdjustments);
