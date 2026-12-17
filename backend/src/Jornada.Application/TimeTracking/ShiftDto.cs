using Jornada.Domain.TimeTracking;

namespace Jornada.Application.TimeTracking;

public record ShiftDto(
    Guid Id,
    DateOnly WorkDate,
    ShiftState State,
    DateTime StartedAtUtc,
    DateTime? EndedAtUtc,
    long WorkedSeconds,
    bool IsLongShift,
    IReadOnlyList<TimeEntryDto> Entries);
