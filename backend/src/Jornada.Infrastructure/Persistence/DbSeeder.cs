using Jornada.Domain.Users;
using Jornada.Infrastructure.Identity;
using Microsoft.AspNetCore.Identity;

namespace Jornada.Infrastructure.Persistence;

public static class DbSeeder
{
    public static async Task SeedUsersAsync(UserManager<AppUser> users, string password)
    {
        var helena = await EnsureAsync(users, password, "helena", "Helena Martins", UserRole.Manager, "Europe/Lisbon", null);
        var marina = await EnsureAsync(users, password, "marina", "Marina Costa", UserRole.Manager, "Europe/Lisbon", helena);
        await EnsureAsync(users, password, "joao", "João Mendes", UserRole.Employee, "Europe/Lisbon", marina);
        await EnsureAsync(users, password, "rafael", "Rafael Alves", UserRole.Employee, "America/Sao_Paulo", marina);
    }

    private static async Task<Guid> EnsureAsync(
        UserManager<AppUser> users, string password, string login, string name,
        UserRole role, string timeZone, Guid? managerId)
    {
        var email = $"{login}@dndgroup.example";
        var existing = await users.FindByEmailAsync(email);
        if (existing is not null)
            return existing.Id;

        var user = new AppUser
        {
            Id = Guid.CreateVersion7(),
            UserName = email,
            Email = email,
            Name = name,
            Role = role,
            TimeZoneId = timeZone,
            ManagerId = managerId
        };

        var result = await users.CreateAsync(user, password);
        if (!result.Succeeded)
            throw new InvalidOperationException(
                string.Join(" ", result.Errors.Select(e => e.Description)));

        return user.Id;
    }
}
