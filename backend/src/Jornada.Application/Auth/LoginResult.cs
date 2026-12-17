namespace Jornada.Application.Auth;

public record LoginResult(string Token, DateTime ExpiresAtUtc, UserProfile User);
