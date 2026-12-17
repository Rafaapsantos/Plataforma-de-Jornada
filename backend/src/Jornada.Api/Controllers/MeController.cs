using Jornada.Application.Auth;
using Microsoft.AspNetCore.Mvc;

namespace Jornada.Api.Controllers;

[ApiController]
[Route("me")]
public class MeController(IAuthService auth) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<UserProfile>(StatusCodes.Status200OK)]
    public async Task<ActionResult<UserProfile>> Get()
    {
        var profile = Guid.TryParse(User.FindFirst("sub")?.Value, out var id)
            ? await auth.GetProfileAsync(id)
            : null;
        return profile is null ? Unauthorized() : profile;
    }
}
