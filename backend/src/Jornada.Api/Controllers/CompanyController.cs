using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;

namespace Jornada.Api.Controllers;

[ApiController]
[Route("company")]
public class CompanyController(IOptions<CompanyOptions> options) : ControllerBase
{
    [AllowAnonymous]
    [HttpGet]
    [ProducesResponseType<CompanyDto>(StatusCodes.Status200OK)]
    public CompanyDto Get() => new(options.Value.Name);
}
