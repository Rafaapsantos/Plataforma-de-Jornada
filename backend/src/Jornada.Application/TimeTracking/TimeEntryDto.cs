using Jornada.Domain.TimeTracking;

namespace Jornada.Application.TimeTracking;

public record TimeEntryDto(Guid Id, TimeEntryType Type, DateTime OccurredAtUtc, string TimeZoneId, string? Note);
