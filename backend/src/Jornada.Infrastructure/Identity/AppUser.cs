using Jornada.Domain.Users;
using Microsoft.AspNetCore.Identity;

namespace Jornada.Infrastructure.Identity;

public class AppUser : IdentityUser<Guid>
{
    public required string Name { get; set; }
    public required UserRole Role { get; set; }
    public required string TimeZoneId { get; set; }
    public Guid? ManagerId { get; set; }
}
