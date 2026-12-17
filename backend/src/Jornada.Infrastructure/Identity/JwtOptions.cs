namespace Jornada.Infrastructure.Identity;

public class JwtOptions
{
    public const string Section = "Jwt";

    public string Issuer { get; set; } = "jornada";
    public string Audience { get; set; } = "jornada-app";
    public string Key { get; set; } = "";
    public int LifetimeHours { get; set; } = 12;
}
