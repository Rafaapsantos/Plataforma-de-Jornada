using Jornada.Domain.TimeTracking;
using Jornada.Infrastructure.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Jornada.Infrastructure.Persistence;

internal class TimeEntryConfiguration : IEntityTypeConfiguration<TimeEntry>
{
    public void Configure(EntityTypeBuilder<TimeEntry> builder)
    {
        builder.Property(e => e.Id).ValueGeneratedNever();
        builder.Property(e => e.Type).HasConversion<string>().HasMaxLength(20);
        builder.Property(e => e.Origin).HasConversion<string>().HasMaxLength(20);
        builder.Property(e => e.TimeZoneId).HasMaxLength(64);
        builder.Property(e => e.Note).HasMaxLength(500);
        builder.HasIndex(e => new { e.UserId, e.OccurredAtUtc });
        builder.HasOne<AppUser>().WithMany().HasForeignKey(e => e.UserId)
            .OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<TimeEntry>().WithMany().HasForeignKey(e => e.ReplacedById)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
