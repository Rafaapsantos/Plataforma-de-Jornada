namespace Jornada.Application.Auth;

public interface IAuthService
{
    Task<LoginResult?> LoginAsync(string email, string password, string origin);

    Task<UserProfile?> GetProfileAsync(Guid userId);

    Task RevokeTokenAsync(string tokenId, DateTime expiresAtUtc);

    Task<bool> IsTokenRevokedAsync(string tokenId);
}
