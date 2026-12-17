using System.ComponentModel.DataAnnotations;
using Jornada.Domain.TimeTracking;

namespace Jornada.Api.Controllers;

public class AdjustmentRequestBody
{
    [Required]
    public Guid? ShiftId { get; set; }

    public Guid? TimeEntryId { get; set; }

    [EnumDataType(typeof(TimeEntryType))]
    public TimeEntryType? Type { get; set; }

    [Required]
    public DateTime? RequestedAtUtc { get; set; }

    [Required, MaxLength(64)]
    public string TimeZoneId { get; set; } = "";

    [Required, MaxLength(500)]
    public string Reason { get; set; } = "";
}
