using System.ComponentModel.DataAnnotations;
using Jornada.Domain.TimeTracking;

namespace Jornada.Api.Controllers;

public class RegisterEntryRequest : TimeZoneRequest
{
    [Required, EnumDataType(typeof(TimeEntryType))]
    public TimeEntryType? Type { get; set; }

    [MaxLength(500)]
    public string? Note { get; set; }
}
