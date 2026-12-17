using System.ComponentModel.DataAnnotations;
using Jornada.Application.Adjustments;
using Jornada.Domain.Adjustments;
using Jornada.Domain.TimeTracking;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Jornada.Api.Controllers;

[ApiController]
public class AdjustmentsController(AdjustmentService adjustments) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirst("sub")!.Value);

    [HttpPost("adjustments")]
    [ProducesResponseType<AdjustmentDto>(StatusCodes.Status201Created)]
    public async Task<ActionResult<AdjustmentDto>> Create(AdjustmentRequestBody body)
    {
        if (body.TimeEntryId is null && body.Type is null)
            ModelState.AddModelError(nameof(body.Type), "Informe o tipo do registro esquecido.");
        if (!ModelState.IsValid || body.RequestedAtUtc is null)
            throw new JourneyRuleException(JourneyError.InvalidAdjustment);

        var created = await adjustments.RequestAsync(
            UserId, body.ShiftId!.Value, body.TimeEntryId, body.Type ?? default,
            DateTime.SpecifyKind(body.RequestedAtUtc.Value.ToUniversalTime(), DateTimeKind.Utc),
            body.TimeZoneId, body.Reason);
        return StatusCode(StatusCodes.Status201Created, created);
    }

    [HttpGet("adjustments")]
    public Task<IReadOnlyList<AdjustmentDto>> Mine(
        [FromQuery] AdjustmentStatus? status,
        [FromQuery, Range(1, 10_000)] int page = 1,
        [FromQuery, Range(1, AdjustmentService.MaxPageSize)] int pageSize = AdjustmentService.MaxPageSize) =>
        adjustments.ListMineAsync(UserId, status, page, pageSize);

    [HttpGet("adjustments/review")]
    [Authorize(Roles = "Manager")]
    public Task<IReadOnlyList<AdjustmentDto>> ForReview(
        [FromQuery] AdjustmentStatus? status,
        [FromQuery, Range(1, 10_000)] int page = 1,
        [FromQuery, Range(1, AdjustmentService.MaxPageSize)] int pageSize = AdjustmentService.MaxPageSize) =>
        adjustments.ListForReviewAsync(UserId, status, page, pageSize);

    [HttpPost("adjustments/{id:guid}/decision")]
    [Authorize(Roles = "Manager")]
    public Task<AdjustmentDto> Decide(Guid id, DecisionRequest body) =>
        adjustments.DecideAsync(UserId, id, body.Approve!.Value);

    [HttpGet("team/today")]
    [Authorize(Roles = "Manager")]
    public Task<IReadOnlyList<TeamMemberDto>> TeamToday() => adjustments.TeamTodayAsync(UserId);
}
