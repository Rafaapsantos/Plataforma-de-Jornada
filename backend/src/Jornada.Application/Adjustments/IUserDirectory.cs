namespace Jornada.Application.Adjustments;

public interface IUserDirectory
{
    Task<UserInfo?> FindAsync(Guid id);
    Task<IReadOnlyDictionary<Guid, UserInfo>> FindManyAsync(IEnumerable<Guid> ids);
    Task<IReadOnlyList<UserInfo>> ReportsOfAsync(Guid managerId);
}
