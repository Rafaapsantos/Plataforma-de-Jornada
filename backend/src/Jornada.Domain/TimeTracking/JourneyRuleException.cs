namespace Jornada.Domain.TimeTracking;

public class JourneyRuleException(JourneyError error) : Exception(error.ToString())
{
    public JourneyError Error { get; } = error;
}
