using Jornada.Application.Adjustments;
using Jornada.Application.TimeTracking;
using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;
using Jornada.Infrastructure;
using Jornada.Infrastructure.Identity;
using Jornada.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace Jornada.Tests;

public sealed class AdjustmentServiceTests : IAsyncLifetime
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
    private Guid _joao, _rafael, _marina, _helena;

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
        async Task<Guid> Id(string login) => (await users.FindByEmailAsync($"{login}@dndgroup.example"))!.Id;
        _joao = await Id("joao");
        _rafael = await Id("rafael");
        _marina = await Id("marina");
        _helena = await Id("helena");
    }

    public async Task DisposeAsync()
    {
        await _provider.DisposeAsync();
        await _connection.DisposeAsync();
    }

    private async Task<T> Call<T>(Func<AdjustmentService, Task<T>> action)
    {
        using var scope = _provider.CreateScope();
        return await action(scope.ServiceProvider.GetRequiredService<AdjustmentService>());
    }

    private async Task<T> Track<T>(Func<TimeTrackingService, Task<T>> action)
    {
        using var scope = _provider.CreateScope();
        return await action(scope.ServiceProvider.GetRequiredService<TimeTrackingService>());
    }

    private Task Register(Guid user, TimeEntryType type) =>
        Track(s => s.RegisterAsync(user, type, Zone, null));

    private async Task<ShiftDto> FullDay(Guid user)
    {
        await Register(user, TimeEntryType.ClockIn);
        _clock.Now = _clock.Now.AddHours(3);
        await Register(user, TimeEntryType.BreakStart);
        _clock.Now = _clock.Now.AddHours(1);
        await Register(user, TimeEntryType.BreakEnd);
        _clock.Now = _clock.Now.AddHours(4);
        await Register(user, TimeEntryType.ClockOut);
        return (await Track(s => s.GetHistoryAsync(user, new(2026, 12, 7), new(2026, 12, 7)))).Single();
    }

    private Task<AdjustmentDto> Ask(
        Guid user, ShiftDto shift, Guid? entryId, TimeEntryType type, DateTime atUtc, string reason = "Esqueci de registrar") =>
        Call(s => s.RequestAsync(user, shift.Id, entryId, type, atUtc, Zone, reason));

    private static DateTime Utc(int hour, int minute = 0) => new(2026, 12, 7, hour, minute, 0, DateTimeKind.Utc);

    [Fact]
    public async Task Approved_correction_replaces_the_entry_and_keeps_the_original()
    {
        var shift = await FullDay(_joao);
        var clockIn = shift.Entries.Single(e => e.Type == TimeEntryType.ClockIn);
        var request = await Ask(_joao, shift, clockIn.Id, TimeEntryType.ClockIn, Utc(8));

        var decided = await Call(s => s.DecideAsync(_marina, request.Id, approve: true));

        Assert.Equal(AdjustmentStatus.Approved, decided.Status);
        Assert.Equal("Marina Costa", decided.DecidedByName);
        var updated = (await Track(s => s.GetHistoryAsync(_joao, new(2026, 12, 7), new(2026, 12, 7)))).Single();
        Assert.Equal(8 * 3600, updated.WorkedSeconds);
        Assert.Equal(Utc(8), updated.StartedAtUtc);
        Assert.Equal(4, updated.Entries.Count);

        using var scope = _provider.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var old = await db.TimeEntries.SingleAsync(e => e.Id == clockIn.Id);
        var replacement = await db.TimeEntries.SingleAsync(e => e.Id == old.ReplacedById);
        Assert.Equal(TimeEntryOrigin.Adjustment, replacement.Origin);
        Assert.Equal(Utc(8), replacement.OccurredAtUtc);
    }

    [Fact]
    public async Task Forgotten_clock_out_is_fixed_by_adjustment()
    {
        await Register(_joao, TimeEntryType.ClockIn);
        _clock.Now = _clock.Now.AddHours(24);
        await Track(s => s.MarkForgottenAsync(_joao, Zone));
        var shift = (await Track(s => s.GetHistoryAsync(_joao, new(2026, 12, 7), new(2026, 12, 7)))).Single();
        Assert.Equal(ShiftState.Incomplete, shift.State);

        var request = await Ask(_joao, shift, null, TimeEntryType.ClockOut, Utc(17));
        await Call(s => s.DecideAsync(_marina, request.Id, approve: true));

        var fixedShift = (await Track(s => s.GetHistoryAsync(_joao, new(2026, 12, 7), new(2026, 12, 7)))).Single();
        Assert.Equal(ShiftState.Closed, fixedShift.State);
        Assert.Equal(8 * 3600, fixedShift.WorkedSeconds);
    }

    [Fact]
    public async Task Rejected_request_changes_nothing()
    {
        var shift = await FullDay(_joao);
        var clockOut = shift.Entries.Single(e => e.Type == TimeEntryType.ClockOut);
        var request = await Ask(_joao, shift, clockOut.Id, TimeEntryType.ClockOut, Utc(16, 30));

        var decided = await Call(s => s.DecideAsync(_marina, request.Id, approve: false));

        Assert.Equal(AdjustmentStatus.Rejected, decided.Status);
        var after = (await Track(s => s.GetHistoryAsync(_joao, new(2026, 12, 7), new(2026, 12, 7)))).Single();
        Assert.Equal(shift.WorkedSeconds, after.WorkedSeconds);
    }

    [Fact]
    public async Task Only_the_direct_manager_can_decide()
    {
        var shift = await FullDay(_joao);
        var request = await Ask(_joao, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8));

        foreach (var other in new[] { _joao, _rafael, _helena })
        {
            var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
                Call(s => s.DecideAsync(other, request.Id, approve: true)));
            Assert.Equal(JourneyError.AdjustmentNotAllowed, error.Error);
        }
    }

    [Fact]
    public async Task A_manager_request_goes_to_their_own_manager()
    {
        var shift = await FullDay(_marina);
        var request = await Ask(_marina, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8));

        var self = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Call(s => s.DecideAsync(_marina, request.Id, approve: true)));
        var decided = await Call(s => s.DecideAsync(_helena, request.Id, approve: true));

        Assert.Equal(JourneyError.AdjustmentNotAllowed, self.Error);
        Assert.Equal(AdjustmentStatus.Approved, decided.Status);
    }

    [Fact]
    public async Task Person_without_a_manager_cannot_request()
    {
        var shift = await FullDay(_helena);

        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Ask(_helena, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8)));

        Assert.Equal(JourneyError.NoApprover, error.Error);
    }

    [Fact]
    public async Task Request_that_breaks_the_order_or_the_future_is_refused()
    {
        var shift = await FullDay(_joao);
        var clockIn = shift.Entries[0].Id;

        foreach (var at in new[] { Utc(12, 30), _clock.Now.UtcDateTime.AddHours(1) })
        {
            var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
                Ask(_joao, shift, clockIn, TimeEntryType.ClockIn, at));
            Assert.Equal(JourneyError.InvalidAdjustment, error.Error);
        }
    }

    [Fact]
    public async Task Reason_is_required()
    {
        var shift = await FullDay(_joao);

        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Ask(_joao, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8), reason: "  ok "));

        Assert.Equal(JourneyError.InvalidAdjustment, error.Error);
    }

    [Fact]
    public async Task Second_open_request_for_the_same_entry_is_refused()
    {
        var shift = await FullDay(_joao);
        var clockIn = shift.Entries[0].Id;
        await Ask(_joao, shift, clockIn, TimeEntryType.ClockIn, Utc(8));

        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Ask(_joao, shift, clockIn, TimeEntryType.ClockIn, Utc(7)));

        Assert.Equal(JourneyError.DuplicateAdjustment, error.Error);
    }

    [Fact]
    public async Task Someone_elses_shift_looks_like_it_does_not_exist()
    {
        var shift = await FullDay(_joao);

        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Ask(_rafael, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8)));

        Assert.Equal(JourneyError.AdjustmentNotFound, error.Error);
    }

    [Fact]
    public async Task A_request_is_decided_only_once()
    {
        var shift = await FullDay(_joao);
        var request = await Ask(_joao, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8));
        await Call(s => s.DecideAsync(_marina, request.Id, approve: true));

        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Call(s => s.DecideAsync(_marina, request.Id, approve: false)));

        Assert.Equal(JourneyError.AdjustmentAlreadyDecided, error.Error);
    }

    [Fact]
    public async Task Lists_show_only_what_each_person_may_see()
    {
        var shift = await FullDay(_joao);
        await Ask(_joao, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8));

        Assert.Single(await Call(s => s.ListMineAsync(_joao, null)));
        Assert.Empty(await Call(s => s.ListMineAsync(_rafael, null)));
        Assert.Single(await Call(s => s.ListForReviewAsync(_marina, AdjustmentStatus.Pending)));
        Assert.Empty(await Call(s => s.ListForReviewAsync(_helena, null)));
    }

    [Fact]
    public async Task Team_view_shows_direct_reports_with_their_state()
    {
        await Register(_joao, TimeEntryType.ClockIn);
        _clock.Now = _clock.Now.AddHours(2);

        var team = await Call(s => s.TeamTodayAsync(_marina));

        Assert.Equal(["João Mendes", "Rafael Alves"], team.Select(t => t.Name));
        var joao = team.Single(t => t.UserId == _joao);
        Assert.Equal(ShiftState.Working, joao.CurrentState);
        Assert.Equal(2 * 3600, joao.WorkedSeconds);
        Assert.Null(team.Single(t => t.UserId == _rafael).CurrentState);
    }

    [Fact]
    public async Task Adjustment_cannot_overlap_another_shift()
    {
        var first = await FullDay(_joao);
        _clock.Now = _clock.Now.AddHours(1);
        await Register(_joao, TimeEntryType.ClockIn);
        var clockOut = first.Entries.Single(e => e.Type == TimeEntryType.ClockOut);
        _clock.Now = _clock.Now.AddHours(2);

        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            Ask(_joao, first, clockOut.Id, TimeEntryType.ClockOut, Utc(19)));

        Assert.Equal(JourneyError.InvalidAdjustment, error.Error);
    }

    [Fact]
    public async Task Concurrent_decision_does_not_overwrite_the_first_one()
    {
        var shift = await FullDay(_joao);
        var created = await Ask(_joao, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8));

        using var scope = _provider.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var stale = await db.AdjustmentRequests.SingleAsync(a => a.Id == created.Id);
        await Call(s => s.DecideAsync(_marina, created.Id, approve: true));

        stale.Status = AdjustmentStatus.Rejected;
        var error = await Assert.ThrowsAsync<JourneyRuleException>(() =>
            scope.ServiceProvider.GetRequiredService<IAdjustmentRepository>().SaveAsync());

        Assert.Equal(JourneyError.ConcurrentUpdate, error.Error);
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task Database_refuses_a_second_pending_request(bool forExistingEntry)
    {
        var shift = await FullDay(_joao);
        Guid? entryId = forExistingEntry ? shift.Entries[0].Id : null;

        using var scope = _provider.CreateScope();
        var repository = scope.ServiceProvider.GetRequiredService<IAdjustmentRepository>();
        AdjustmentRequest Pending() => new()
        {
            UserId = _joao,
            ShiftId = shift.Id,
            TimeEntryId = entryId,
            Type = TimeEntryType.ClockIn,
            RequestedAtUtc = Utc(8),
            TimeZoneId = Zone,
            Reason = "Esqueci de registrar",
            CreatedAtUtc = _clock.Now.UtcDateTime
        };

        repository.Add(Pending());
        await repository.SaveAsync();
        repository.Add(Pending());
        var error = await Assert.ThrowsAsync<JourneyRuleException>(repository.SaveAsync);

        Assert.Equal(JourneyError.DuplicateAdjustment, error.Error);
    }

    [Fact]
    public async Task Lists_are_paged()
    {
        var shift = await FullDay(_joao);
        await Ask(_joao, shift, shift.Entries[0].Id, TimeEntryType.ClockIn, Utc(8));
        _clock.Now = _clock.Now.AddMinutes(1);
        await Ask(_joao, shift, shift.Entries[^1].Id, TimeEntryType.ClockOut, Utc(16));

        var first = await Call(s => s.ListMineAsync(_joao, null, page: 1, pageSize: 1));
        var second = await Call(s => s.ListMineAsync(_joao, null, page: 2, pageSize: 1));

        Assert.Equal(TimeEntryType.ClockOut, Assert.Single(first).Type);
        Assert.Equal(TimeEntryType.ClockIn, Assert.Single(second).Type);
    }

    [Fact]
    public async Task Team_view_shows_each_report()
    {
        await Register(_joao, TimeEntryType.ClockIn);
        _clock.Now = _clock.Now.AddHours(2);

        var team = await Call(s => s.TeamTodayAsync(_marina));

        var joao = team.Single(m => m.UserId == _joao);
        Assert.Equal(ShiftState.Working, joao.CurrentState);
        Assert.Equal(2 * 3600, joao.WorkedSeconds);
        Assert.Null(team.Single(m => m.UserId == _rafael).CurrentState);
    }
}
