using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;
using Jornada.Infrastructure.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Jornada.Infrastructure.Persistence;

internal class AdjustmentRequestConfiguration : IEntityTypeConfiguration<AdjustmentRequest>
{
    public void Configure(EntityTypeBuilder<AdjustmentRequest> builder)
    {
        builder.Property(a => a.Type).HasConversion<string>().HasMaxLength(20);
        builder.Property(a => a.Status).HasConversion<string>().HasMaxLength(20).IsConcurrencyToken();
        builder.Property(a => a.TimeZoneId).HasMaxLength(64);
        builder.Property(a => a.Reason).HasMaxLength(500);
        builder.HasIndex(a => new { a.UserId, a.Status });
        builder.HasIndex(a => a.ShiftId);
        builder.HasIndex(a => new { a.ShiftId, a.TimeEntryId }, "IX_Adjustments_OnePendingPerEntry").IsUnique()
            .HasFilter("\"Status\" = 'Pending' AND \"TimeEntryId\" IS NOT NULL");
        builder.HasIndex(a => new { a.ShiftId, a.Type }, "IX_Adjustments_OnePendingPerMissingEntry").IsUnique()
            .HasFilter("\"Status\" = 'Pending' AND \"TimeEntryId\" IS NULL");
        builder.HasOne<AppUser>().WithMany().HasForeignKey(a => a.UserId)
            .OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<AppUser>().WithMany().HasForeignKey(a => a.DecidedById)
            .OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<TimeEntry>().WithMany().HasForeignKey(a => a.TimeEntryId)
            .OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Shift>().WithMany().HasForeignKey(a => a.ShiftId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
