using Jornada.Domain.TimeTracking;
using Jornada.Infrastructure.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Jornada.Infrastructure.Persistence;

internal class ShiftConfiguration : IEntityTypeConfiguration<Shift>
{
    public void Configure(EntityTypeBuilder<Shift> builder)
    {
        builder.Property(s => s.Id).ValueGeneratedNever();
        builder.Property(s => s.State).HasConversion<string>().HasMaxLength(20);
        builder.Property(s => s.Version).IsConcurrencyToken();
        builder.HasIndex(s => new { s.UserId, s.WorkDate });

        builder.HasIndex(s => s.UserId, "IX_Shifts_OneOpenPerUser").IsUnique()
            .HasFilter("\"State\" IN ('Working', 'OnBreak')");
        builder.HasOne<AppUser>().WithMany().HasForeignKey(s => s.UserId)
            .OnDelete(DeleteBehavior.Restrict);
        builder.HasMany(s => s.Entries).WithOne().HasForeignKey(e => e.ShiftId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
