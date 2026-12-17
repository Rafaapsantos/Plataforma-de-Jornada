using Jornada.Domain.TimeTracking;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;

namespace Jornada.Api;

public class JourneyExceptionHandler(IProblemDetailsService problems) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext context, Exception exception, CancellationToken ct)
    {
        if (exception is not JourneyRuleException rule)
            return false;

        context.Response.StatusCode = JourneyProblems.StatusOf(rule.Error);
        if (context.Response.StatusCode == StatusCodes.Status401Unauthorized)
            context.Response.Headers.WWWAuthenticate = "Bearer";

        var code = System.Text.Json.JsonNamingPolicy.SnakeCaseLower.ConvertName(rule.Error.ToString());
        var details = new ProblemDetails { Title = JourneyProblems.TitleOf(rule.Error), Status = context.Response.StatusCode };
        details.Extensions["code"] = code;

        return await problems.TryWriteAsync(new ProblemDetailsContext
        {
            HttpContext = context,
            ProblemDetails = details
        });
    }
}
