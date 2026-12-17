using Jornada.Domain.TimeTracking;

namespace Jornada.Application.TimeTracking;

public interface IShiftRepository
{
    Task<Shift?> GetOpenAsync(Guid userId);
    Task<Shift?> GetAsync(Guid shiftId);
    Task<IReadOnlyList<Shift>> ListByIdsAsync(IReadOnlyCollection<Guid> ids);
    Task<IReadOnlyList<Shift>> ListAsync(Guid userId, DateOnly from, DateOnly to);
    Task<IReadOnlyList<Shift>> ListForTeamAsync(IReadOnlyCollection<Guid> userIds, DateOnly from, DateOnly to);
    Task<IReadOnlyList<Shift>> ListOverlapCandidatesAsync(Guid userId, Guid exceptShiftId, DateTime startUtc, DateTime endUtc);
    void Add(Shift shift);

    Task SaveAsync();
}
