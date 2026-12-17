using Jornada.Application.Adjustments;
using Jornada.Application.Auth;
using Jornada.Application.TimeTracking;
using Jornada.Infrastructure.Identity;
using Jornada.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace Jornada.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services, Action<DbContextOptionsBuilder> database)
    {
        services.AddDbContext<AppDbContext>(database);
        services.AddIdentityCore<AppUser>(options =>
            {
                options.User.RequireUniqueEmail = true;
            })
            .AddEntityFrameworkStores<AppDbContext>();

        services.AddSingleton(TimeProvider.System);
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<IShiftRepository, ShiftRepository>();
        services.AddScoped<TimeTrackingService>();
        services.AddScoped<IAdjustmentRepository, AdjustmentRepository>();
        services.AddScoped<IUserDirectory, UserDirectory>();
        services.AddScoped<AdjustmentService>();
        return services;
    }
}
