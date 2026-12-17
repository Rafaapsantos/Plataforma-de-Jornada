using Jornada.Application.Auth;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Jornada.Api.Controllers;

[ApiController]
[Route("auth")]
public class AuthController(IAuthService auth) : ControllerBase
{
    [AllowAnonymous]
    [EnableRateLimiting("login")]
    [HttpPost("login")]
    [ProducesResponseType<LoginResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status429TooManyRequests)]
    public async Task<ActionResult<LoginResult>> Login(LoginRequest request)
    {
        var result = await auth.LoginAsync(
            request.Email, request.Password, HttpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown");
        return result is null
            ? Problem(title: "E-mail ou senha inválidos.", statusCode: StatusCodes.Status401Unauthorized)
            : result;
    }

    [HttpPost("logout")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Logout()
    {
        if (User.FindFirst("jti")?.Value is { } tokenId && long.TryParse(User.FindFirst("exp")?.Value, out var exp))
            await auth.RevokeTokenAsync(tokenId, DateTimeOffset.FromUnixTimeSeconds(exp).UtcDateTime);

        return NoContent();
    }
}
