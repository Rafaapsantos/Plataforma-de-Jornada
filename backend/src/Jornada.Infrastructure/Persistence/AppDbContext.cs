using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;
using Jornada.Infrastructure.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Jornada.Infrastructure.Persistence;

public class AppDbContext(DbContextOptions<AppDbContext> options)
    : IdentityUserContext<AppUser, Guid>(options)
{
    public DbSet<RevokedToken> RevokedTokens => Set<RevokedToken>();
    public DbSet<LoginAttempt> LoginAttempts => Set<LoginAttempt>();
    public DbSet<Shift> Shifts => Set<Shift>();
    public DbSet<TimeEntry> TimeEntries => Set<TimeEntry>();
    public DbSet<AdjustmentRequest> AdjustmentRequests => Set<AdjustmentRequest>();

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);
        builder.ApplyConfigurationsFromAssembly(typeof(AppDbContext).Assembly);
    }
}
