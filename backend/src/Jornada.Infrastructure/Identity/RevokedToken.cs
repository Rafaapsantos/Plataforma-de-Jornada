namespace Jornada.Infrastructure.Identity;

public class RevokedToken
{
    public required string Id { get; init; }
    public required DateTime ExpiresAtUtc { get; init; }
}
