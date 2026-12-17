namespace Jornada.Infrastructure.Identity;

public class LoginAttempt
{
    public required Guid UserId { get; init; }
    public required string Origin { get; init; }
    public int Failures { get; set; }
    public int Lockouts { get; set; }
    public DateTime? LockedUntilUtc { get; set; }
    public DateTime LastFailureUtc { get; set; }
}
