using System.Data.Common;
using Jornada.Application.TimeTracking;
using Jornada.Domain.TimeTracking;
using Microsoft.EntityFrameworkCore;

namespace Jornada.Infrastructure.Persistence;

public class ShiftRepository(AppDbContext db) : IShiftRepository
{
    public Task<Shift?> GetOpenAsync(Guid userId) =>
        db.Shifts.Include(s => s.Entries).SingleOrDefaultAsync(s =>
            s.UserId == userId && (s.State == ShiftState.Working || s.State == ShiftState.OnBreak));

    public Task<Shift?> GetAsync(Guid shiftId) =>
        db.Shifts.Include(s => s.Entries).SingleOrDefaultAsync(s => s.Id == shiftId);

    public async Task<IReadOnlyList<Shift>> ListByIdsAsync(IReadOnlyCollection<Guid> ids) =>
        await db.Shifts.Include(s => s.Entries).Where(s => ids.Contains(s.Id)).ToListAsync();

    public async Task<IReadOnlyList<Shift>> ListAsync(Guid userId, DateOnly from, DateOnly to) =>
        await db.Shifts.Include(s => s.Entries)
            .Where(s => s.UserId == userId && s.WorkDate >= from && s.WorkDate <= to)
            .OrderBy(s => s.StartedAtUtc)
            .ToListAsync();

    public async Task<IReadOnlyList<Shift>> ListForTeamAsync(
        IReadOnlyCollection<Guid> userIds, DateOnly from, DateOnly to) =>
        await db.Shifts.Include(s => s.Entries)
            .Where(s => userIds.Contains(s.UserId) &&
                (s.State == ShiftState.Working || s.State == ShiftState.OnBreak ||
                    s.WorkDate >= from && s.WorkDate <= to))
            .OrderBy(s => s.StartedAtUtc)
            .ToListAsync();

    public async Task<IReadOnlyList<Shift>> ListOverlapCandidatesAsync(
        Guid userId, Guid exceptShiftId, DateTime startUtc, DateTime endUtc) =>
        await db.Shifts.Include(s => s.Entries)
            .Where(s => s.UserId == userId && s.Id != exceptShiftId && s.StartedAtUtc < endUtc &&
                (s.EndedAtUtc == null || s.EndedAtUtc > startUtc))
            .ToListAsync();

    public void Add(Shift shift) => db.Shifts.Add(shift);

    public async Task SaveAsync()
    {
        try
        {
            await db.SaveChangesAsync();
        }
        catch (DbUpdateException ex) when (IsConflict(ex))
        {
            throw new JourneyRuleException(JourneyError.ConcurrentUpdate);
        }
    }

    internal static bool IsConflict(DbUpdateException ex) =>
        ex is DbUpdateConcurrencyException ||
        ex.InnerException is DbException inner &&
        (inner.SqlState == "23505" || inner.Message.Contains("UNIQUE constraint"));
}
