using Jornada.Domain.TimeTracking;

namespace Jornada.Application.TimeTracking;

public record TodayDto(
    ShiftState? CurrentState,
    IReadOnlyList<TimeEntryType> AllowedActions,
    bool NeedsConfirmation,
    long WorkedSeconds,
    IReadOnlyList<ShiftDto> Shifts);
