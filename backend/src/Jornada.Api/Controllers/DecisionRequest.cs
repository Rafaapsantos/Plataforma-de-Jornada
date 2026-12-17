using System.ComponentModel.DataAnnotations;

namespace Jornada.Api.Controllers;

public class DecisionRequest
{
    [Required]
    public bool? Approve { get; set; }
}
