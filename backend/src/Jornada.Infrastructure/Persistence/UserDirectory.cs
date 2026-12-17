using Jornada.Application.Adjustments;
using Microsoft.EntityFrameworkCore;

namespace Jornada.Infrastructure.Persistence;

public class UserDirectory(AppDbContext db) : IUserDirectory
{
    public Task<UserInfo?> FindAsync(Guid id) =>
        db.Users.Where(u => u.Id == id)
            .Select(u => new UserInfo(u.Id, u.Name, u.Role, u.TimeZoneId, u.ManagerId))
            .SingleOrDefaultAsync();

    public async Task<IReadOnlyDictionary<Guid, UserInfo>> FindManyAsync(IEnumerable<Guid> ids)
    {
        var wanted = ids.Distinct().ToList();
        return await db.Users.Where(u => wanted.Contains(u.Id))
            .Select(u => new UserInfo(u.Id, u.Name, u.Role, u.TimeZoneId, u.ManagerId))
            .ToDictionaryAsync(u => u.Id);
    }

    public async Task<IReadOnlyList<UserInfo>> ReportsOfAsync(Guid managerId) =>
        await db.Users.Where(u => u.ManagerId == managerId)
            .Select(u => new UserInfo(u.Id, u.Name, u.Role, u.TimeZoneId, u.ManagerId))
            .ToListAsync();
}
