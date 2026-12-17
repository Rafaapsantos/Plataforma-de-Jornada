using Jornada.Application.Adjustments;
using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;
using Microsoft.EntityFrameworkCore;

namespace Jornada.Infrastructure.Persistence;

public class AdjustmentRepository(AppDbContext db) : IAdjustmentRepository
{
    public Task<AdjustmentRequest?> GetAsync(Guid id) =>
        db.AdjustmentRequests.SingleOrDefaultAsync(a => a.Id == id);

    public async Task<IReadOnlyList<AdjustmentRequest>> ListAsync(
        IReadOnlyCollection<Guid> userIds, AdjustmentStatus? status, int page, int pageSize) =>
        await db.AdjustmentRequests
            .Where(a => userIds.Contains(a.UserId) && (status == null || a.Status == status))
            .OrderByDescending(a => a.CreatedAtUtc)
            .ThenByDescending(a => a.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

    public async Task<IReadOnlyDictionary<Guid, int>> CountPendingAsync(IReadOnlyCollection<Guid> userIds) =>
        await db.AdjustmentRequests
            .Where(a => userIds.Contains(a.UserId) && a.Status == AdjustmentStatus.Pending)
            .GroupBy(a => a.UserId)
            .Select(g => new { g.Key, Count = g.Count() })
            .ToDictionaryAsync(g => g.Key, g => g.Count);

    public Task<bool> HasPendingAsync(Guid shiftId, Guid? entryId, TimeEntryType type) =>
        db.AdjustmentRequests.AnyAsync(a =>
            a.Status == AdjustmentStatus.Pending && a.ShiftId == shiftId &&
            (entryId != null ? a.TimeEntryId == entryId : a.TimeEntryId == null && a.Type == type));

    public void Add(AdjustmentRequest request) => db.AdjustmentRequests.Add(request);

    public async Task SaveAsync()
    {
        try
        {
            await db.SaveChangesAsync();
        }
        catch (DbUpdateException ex) when (ShiftRepository.IsConflict(ex))
        {
            var duplicate = ex is not DbUpdateConcurrencyException &&
                ex.Entries.Any(e => e.Entity is AdjustmentRequest && e.State == EntityState.Added);
            throw new JourneyRuleException(
                duplicate ? JourneyError.DuplicateAdjustment : JourneyError.ConcurrentUpdate);
        }
    }
}
