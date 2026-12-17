using Jornada.Domain.Users;

namespace Jornada.Application.Auth;

public record UserProfile(Guid Id, string Name, string Email, UserRole Role, string TimeZoneId);
