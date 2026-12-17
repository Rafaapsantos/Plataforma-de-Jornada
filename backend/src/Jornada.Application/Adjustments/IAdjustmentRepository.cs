using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;

namespace Jornada.Application.Adjustments;

public interface IAdjustmentRepository
{
    Task<AdjustmentRequest?> GetAsync(Guid id);
    Task<IReadOnlyList<AdjustmentRequest>> ListAsync(
        IReadOnlyCollection<Guid> userIds, AdjustmentStatus? status, int page, int pageSize);
    Task<IReadOnlyDictionary<Guid, int>> CountPendingAsync(IReadOnlyCollection<Guid> userIds);
    Task<bool> HasPendingAsync(Guid shiftId, Guid? entryId, TimeEntryType type);
    void Add(AdjustmentRequest request);

    Task SaveAsync();
}
