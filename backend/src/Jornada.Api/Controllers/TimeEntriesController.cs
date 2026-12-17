using System.ComponentModel.DataAnnotations;
using Jornada.Application.TimeTracking;
using Microsoft.AspNetCore.Mvc;

namespace Jornada.Api.Controllers;

[ApiController]
public class TimeEntriesController(TimeTrackingService tracking) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirst("sub")!.Value);

    [HttpPost("time-entries")]
    [ProducesResponseType<TodayDto>(StatusCodes.Status201Created)]
    public async Task<ActionResult<TodayDto>> Register(RegisterEntryRequest request)
    {
        var today = await tracking.RegisterAsync(UserId, request.Type!.Value, request.TimeZoneId, request.Note);
        return StatusCode(StatusCodes.Status201Created, today);
    }

    [HttpGet("time-entries/today")]
    public Task<TodayDto> Today([FromQuery, Required] string timeZoneId) =>
        tracking.GetTodayAsync(UserId, timeZoneId);

    [HttpGet("time-entries")]
    public Task<IReadOnlyList<ShiftDto>> History([FromQuery, Required] DateOnly? from, [FromQuery, Required] DateOnly? to) =>
        tracking.GetHistoryAsync(UserId, from!.Value, to!.Value);

    [HttpPost("shifts/current/continue")]
    public Task<TodayDto> ContinueWorking(TimeZoneRequest request) =>
        tracking.ConfirmStillWorkingAsync(UserId, request.TimeZoneId);

    [HttpPost("shifts/current/forgot")]
    public Task<TodayDto> ForgotToClockOut(TimeZoneRequest request) =>
        tracking.MarkForgottenAsync(UserId, request.TimeZoneId);
}
