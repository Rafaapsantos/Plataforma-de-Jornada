using System.ComponentModel.DataAnnotations;

namespace Jornada.Api.Controllers;

public class TimeZoneRequest
{
    [Required, MaxLength(64)]
    public string TimeZoneId { get; set; } = "";
}
