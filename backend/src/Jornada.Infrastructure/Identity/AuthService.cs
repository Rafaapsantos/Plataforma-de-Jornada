using System.Text;
using Jornada.Application.Auth;
using Jornada.Domain.Users;
using Jornada.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace Jornada.Infrastructure.Identity;

public class AuthService(
    UserManager<AppUser> users,
    IPasswordHasher<AppUser> hasher,
    IOptions<JwtOptions> options,
    AppDbContext db,
    TimeProvider clock)
    : IAuthService
{
    private const int FailuresBeforeLockout = 5;
    private static readonly TimeSpan[] LockoutSteps =
        [TimeSpan.FromMinutes(1), TimeSpan.FromMinutes(5), TimeSpan.FromMinutes(15), TimeSpan.FromHours(1)];
    private static readonly TimeSpan LockoutMemory = TimeSpan.FromHours(24);
    private static readonly AppUser Decoy = new()
    {
        Name = "", Role = UserRole.Employee, TimeZoneId = "UTC"
    };

    public async Task<LoginResult?> LoginAsync(string email, string password, string origin)
    {
        var user = await users.FindByEmailAsync(email);
        if (user is null)
            return RefuseWithSameCost(password);

        var now = clock.GetUtcNow().UtcDateTime;
        var attempt = await db.LoginAttempts.FindAsync(user.Id, origin);
        if (attempt?.LockedUntilUtc > now)
            return RefuseWithSameCost(password);

        if (!await users.CheckPasswordAsync(user, password))
        {
            await RegisterFailureAsync(user.Id, origin, attempt, now);
            return null;
        }

        if (attempt is not null)
        {
            db.LoginAttempts.Remove(attempt);
            await db.SaveChangesAsync();
        }

        var jwt = options.Value;
        var expires = now.AddHours(jwt.LifetimeHours);
        var token = new JsonWebTokenHandler().CreateToken(new SecurityTokenDescriptor
        {
            Issuer = jwt.Issuer,
            Audience = jwt.Audience,
            IssuedAt = now,
            NotBefore = now,
            Expires = expires,
            Claims = new Dictionary<string, object>
            {
                ["jti"] = Guid.NewGuid().ToString("N"),
                ["sub"] = user.Id.ToString(),
                ["role"] = user.Role.ToString()
            },
            SigningCredentials = new SigningCredentials(
                new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.Key)),
                SecurityAlgorithms.HmacSha256)
        });

        return new LoginResult(token, expires, ToProfile(user));
    }

    private LoginResult? RefuseWithSameCost(string password)
    {
        hasher.HashPassword(Decoy, password);
        return null;
    }

    private async Task RegisterFailureAsync(Guid userId, string origin, LoginAttempt? attempt, DateTime now)
    {
        if (attempt is null)
        {
            attempt = new LoginAttempt { UserId = userId, Origin = origin };
            db.LoginAttempts.Add(attempt);
        }
        else if (now - attempt.LastFailureUtc > LockoutMemory)
        {
            attempt.Lockouts = 0;
        }

        attempt.Failures++;
        attempt.LastFailureUtc = now;
        if (attempt.Failures >= FailuresBeforeLockout)
        {
            attempt.LockedUntilUtc = now + LockoutSteps[Math.Min(attempt.Lockouts, LockoutSteps.Length - 1)];
            attempt.Lockouts++;
            attempt.Failures = 0;
        }

        await db.SaveChangesAsync();
    }

    public async Task<UserProfile?> GetProfileAsync(Guid userId)
    {
        var user = await users.FindByIdAsync(userId.ToString());
        return user is null ? null : ToProfile(user);
    }

    public async Task RevokeTokenAsync(string tokenId, DateTime expiresAtUtc)
    {
        var now = clock.GetUtcNow().UtcDateTime;
        await db.RevokedTokens.Where(t => t.ExpiresAtUtc < now).ExecuteDeleteAsync();

        if (!await IsTokenRevokedAsync(tokenId))
        {
            db.RevokedTokens.Add(new RevokedToken { Id = tokenId, ExpiresAtUtc = expiresAtUtc });
            await db.SaveChangesAsync();
        }
    }

    public Task<bool> IsTokenRevokedAsync(string tokenId) =>
        db.RevokedTokens.AnyAsync(t => t.Id == tokenId);

    private static UserProfile ToProfile(AppUser user) =>
        new(user.Id, user.Name, user.Email!, user.Role, user.TimeZoneId);
}
