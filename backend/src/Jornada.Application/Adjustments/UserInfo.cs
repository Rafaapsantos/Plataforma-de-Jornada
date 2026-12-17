using Jornada.Domain.Users;

namespace Jornada.Application.Adjustments;

public record UserInfo(Guid Id, string Name, UserRole Role, string TimeZoneId, Guid? ManagerId);
