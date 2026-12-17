using Jornada.Application.Auth;
using Jornada.Domain.Users;
using Jornada.Infrastructure;
using Jornada.Infrastructure.Identity;
using Jornada.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.JsonWebTokens;

namespace Jornada.Tests;

public sealed class AuthServiceTests : IAsyncLifetime
{
    private const string Email = "marina@dndgroup.example";
    private const string Password = "Teste#12345";
    private const string Home = "10.0.0.1";
    private const string Other = "203.0.113.9";

    private sealed class FakeClock : TimeProvider
    {
        public DateTimeOffset Now { get; set; } = new(2026, 12, 7, 9, 0, 0, TimeSpan.Zero);
        public override DateTimeOffset GetUtcNow() => Now;
    }

    private sealed class CountingHasher : IPasswordHasher<AppUser>
    {
        private readonly PasswordHasher<AppUser> _inner = new();
        public int Hashes { get; private set; }

        public string HashPassword(AppUser user, string password)
        {
            Hashes++;
            return _inner.HashPassword(user, password);
        }

        public PasswordVerificationResult VerifyHashedPassword(AppUser user, string hashedPassword, string providedPassword)
        {
            Hashes++;
            return _inner.VerifyHashedPassword(user, hashedPassword, providedPassword);
        }
    }

    private readonly FakeClock _clock = new();
    private readonly CountingHasher _hasher = new();

    private readonly SqliteConnection _connection = new("Data Source=:memory:");
    private ServiceProvider _provider = null!;
    private IServiceScope _scope = null!;
    private IAuthService _auth = null!;

    public async Task InitializeAsync()
    {
        await _connection.OpenAsync();
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddInfrastructure(db => db.UseSqlite(_connection));
        services.Configure<JwtOptions>(o => o.Key = new string('k', 64));
        services.AddSingleton<TimeProvider>(_clock);
        services.AddSingleton<IPasswordHasher<AppUser>>(_hasher);

        _provider = services.BuildServiceProvider();
        _scope = _provider.CreateScope();
        await _scope.ServiceProvider.GetRequiredService<AppDbContext>().Database.EnsureCreatedAsync();
        await DbSeeder.SeedUsersAsync(
            _scope.ServiceProvider.GetRequiredService<UserManager<AppUser>>(), Password);
        _auth = _scope.ServiceProvider.GetRequiredService<IAuthService>();
    }

    public async Task DisposeAsync()
    {
        _scope.Dispose();
        await _provider.DisposeAsync();
        await _connection.DisposeAsync();
    }

    [Fact]
    public async Task Login_with_valid_password_returns_token_with_role()
    {
        var result = await _auth.LoginAsync(Email, Password, Home);

        Assert.NotNull(result);
        var token = new JsonWebToken(result.Token);
        Assert.Equal(result.User.Id.ToString(), token.Subject);
        Assert.Equal(nameof(UserRole.Manager), token.GetClaim("role").Value);
        Assert.Equal(TimeSpan.FromHours(12), token.ValidTo - token.IssuedAt);
    }

    [Theory]
    [InlineData(Email, "senha-errada")]
    [InlineData("ninguem@dndgroup.example", Password)]
    public async Task Login_with_invalid_credentials_is_refused(string email, string password)
    {
        Assert.Null(await _auth.LoginAsync(email, password, Home));
    }

    private async Task FailFiveTimesAsync(string origin)
    {
        for (var attempt = 0; attempt < 5; attempt++)
            await _auth.LoginAsync(Email, "senha-errada", origin);
    }

    [Fact]
    public async Task Login_is_locked_after_five_wrong_passwords_from_the_same_origin()
    {
        await FailFiveTimesAsync(Home);

        Assert.Null(await _auth.LoginAsync(Email, Password, Home));
    }

    [Fact]
    public async Task Wrong_passwords_from_another_origin_do_not_lock_the_owner_out()
    {
        await FailFiveTimesAsync(Other);

        Assert.NotNull(await _auth.LoginAsync(Email, Password, Home));
        Assert.Null(await _auth.LoginAsync(Email, Password, Other));
    }

    [Fact]
    public async Task Lockout_ends_and_grows_with_each_new_series_of_failures()
    {
        await FailFiveTimesAsync(Home);
        _clock.Now = _clock.Now.AddSeconds(61);
        await FailFiveTimesAsync(Home);

        _clock.Now = _clock.Now.AddMinutes(2);
        Assert.Null(await _auth.LoginAsync(Email, Password, Home));
        _clock.Now = _clock.Now.AddMinutes(4);
        Assert.NotNull(await _auth.LoginAsync(Email, Password, Home));
    }

    [Fact]
    public async Task Successful_login_clears_the_failure_count()
    {
        for (var attempt = 0; attempt < 4; attempt++)
            await _auth.LoginAsync(Email, "senha-errada", Home);
        Assert.NotNull(await _auth.LoginAsync(Email, Password, Home));

        for (var attempt = 0; attempt < 4; attempt++)
            await _auth.LoginAsync(Email, "senha-errada", Home);

        Assert.NotNull(await _auth.LoginAsync(Email, Password, Home));
    }

    [Fact]
    public async Task Refusals_do_the_same_hashing_work_whether_or_not_the_account_exists()
    {
        await _auth.LoginAsync(Email, "senha-errada", Home);
        var wrongPassword = _hasher.Hashes;

        var before = _hasher.Hashes;
        await _auth.LoginAsync("ninguem@dndgroup.example", "senha-errada", Home);
        var unknownAccount = _hasher.Hashes - before;

        await FailFiveTimesAsync(Other);
        before = _hasher.Hashes;
        await _auth.LoginAsync(Email, "senha-errada", Other);
        var lockedAccount = _hasher.Hashes - before;

        Assert.Equal(1, unknownAccount);
        Assert.Equal(1, lockedAccount);
        Assert.True(wrongPassword >= 1);
    }

    [Fact]
    public async Task Revoked_token_is_remembered()
    {
        var token = new JsonWebToken((await _auth.LoginAsync(Email, Password, Home))!.Token);
        Assert.False(await _auth.IsTokenRevokedAsync(token.Id));

        await _auth.RevokeTokenAsync(token.Id, token.ValidTo);
        await _auth.RevokeTokenAsync(token.Id, token.ValidTo);

        Assert.True(await _auth.IsTokenRevokedAsync(token.Id));
    }
}
