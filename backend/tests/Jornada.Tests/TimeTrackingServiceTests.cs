using Jornada.Application.TimeTracking;
using Jornada.Domain.TimeTracking;
using Jornada.Infrastructure;
using Jornada.Infrastructure.Identity;
using Jornada.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace Jornada.Tests;

public sealed class TimeTrackingServiceTests : IAsyncLifetime
{
    private const string Zone = "Europe/Lisbon";

    private sealed class FakeClock : TimeProvider
    {
        public DateTimeOffset Now { get; set; } = new(2026, 12, 7, 9, 0, 0, TimeSpan.Zero);
        public override DateTimeOffset GetUtcNow() => Now;
    }

    private readonly SqliteConnection _connection = new("Data Source=:memory:");
    private readonly FakeClock _clock = new();
    private ServiceProvider _provider = null!;
    private Guid _userId;

    public async Task InitializeAsync()
    {
        await _connection.OpenAsync();
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddInfrastructure(db => db.UseSqlite(_connection));
        services.AddSingleton<TimeProvider>(_clock);
        _provider = services.BuildServiceProvider();

        using var scope = _provider.CreateScope();
        await scope.ServiceProvider.GetRequiredService<AppDbContext>().Database.EnsureCreatedAsync();
        var users = scope.ServiceProvider.GetRequiredService<UserManager<AppUser>>();
        await DbSeeder.SeedUsersAsync(users, "Teste#12345");
        _userId = (await users.FindByEmailAsync("joao@dndgroup.example"))!.Id;
    }

    public async Task DisposeAsync()
    {
        await _provider.DisposeAsync();
        await _connection.DisposeAsync();
    }

    private async Task<T> Call<T>(Func<TimeTrackingService, Task<T>> action)
    {
        using var scope = _provider.CreateScope();
        return await action(scope.ServiceProvider.GetRequiredService<TimeTrackingService>());
    }

    private Task<TodayDto> Register(TimeEntryType type) =>
        Call(s => s.RegisterAsync(_userId, type, Zone, null));

    [Fact]
    public async Task Full_day_is_saved_and_shows_in_history()
    {
        await Register(TimeEntryType.ClockIn);
        _clock.Now = _clock.Now.AddHours(3);
        await Register(TimeEntryType.BreakStart);
        _clock.Now = _clock.Now.AddHours(1);
        await Register(TimeEntryType.BreakEnd);
        _clock.Now = _clock.Now.AddHours(5);
        var today = await Register(TimeEntryType.ClockOut);

        Assert.Null(today.CurrentState);
        Assert.Equal([TimeEntryType.ClockIn], today.AllowedActions);
        var history = await Call(s => s.GetHistoryAsync(_userId, new(2026, 12, 7), new(2026, 12, 7)));
        var shift = Assert.Single(history);
        Assert.Equal(4, shift.Entries.Count);
        Assert.Equal(8 * 3600, shift.WorkedSeconds);
    }

    [Fact]
    public async Task Second_clock_in_is_refused()
    {
        await Register(TimeEntryType.ClockIn);

        var error = await Assert.ThrowsAsync<JourneyRuleException>(() => Register(TimeEntryType.ClockIn));

        Assert.Equal(JourneyError.InvalidSequence, error.Error);
    }

    [Fact]
    public async Task Forgotten_shift_allows_a_new_clock_in()
    {
        await Register(TimeEntryType.ClockIn);
        _clock.Now = _clock.Now.AddHours(24);

        var forgot = await Call(s => s.MarkForgottenAsync(_userId, Zone));
        var today = await Register(TimeEntryType.ClockIn);

        Assert.Equal([TimeEntryType.ClockIn], forgot.AllowedActions);
        Assert.Equal(ShiftState.Working, today.CurrentState);
    }

    [Fact]
    public async Task Two_simultaneous_requests_save_only_one()
    {
        await Register(TimeEntryType.ClockIn);
        using var first = _provider.CreateScope();
        using var second = _provider.CreateScope();
        var repositoryA = first.ServiceProvider.GetRequiredService<IShiftRepository>();
        var repositoryB = second.ServiceProvider.GetRequiredService<IShiftRepository>();
        var a = (await repositoryA.GetOpenAsync(_userId))!;
        var b = (await repositoryB.GetOpenAsync(_userId))!;

        a.Register(TimeEntryType.BreakStart, _clock.Now.UtcDateTime, Zone);
        b.Register(TimeEntryType.BreakStart, _clock.Now.UtcDateTime, Zone);
        await repositoryA.SaveAsync();
        var error = await Assert.ThrowsAsync<JourneyRuleException>(() => repositoryB.SaveAsync());

        Assert.Equal(JourneyError.ConcurrentUpdate, error.Error);
    }

    [Fact]
    public async Task Database_refuses_two_open_shifts_for_the_same_person()
    {
        await Register(TimeEntryType.ClockIn);
        using var scope = _provider.CreateScope();
        var repository = scope.ServiceProvider.GetRequiredService<IShiftRepository>();

        repository.Add(Shift.Start(_userId, _clock.Now.UtcDateTime, TimeZoneInfo.FindSystemTimeZoneById(Zone)));
        var error = await Assert.ThrowsAsync<JourneyRuleException>(() => repository.SaveAsync());

        Assert.Equal(JourneyError.ConcurrentUpdate, error.Error);
    }

    [Fact]
    public async Task Unknown_time_zone_is_refused()
    {
        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Call(s => s.RegisterAsync(_userId, TimeEntryType.ClockIn, "Marte/Olympus", null)));

        Assert.Equal(JourneyError.InvalidTimeZone, error.Error);
    }
}
