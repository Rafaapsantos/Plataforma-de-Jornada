namespace Jornada.Domain.TimeTracking;

public enum JourneyError
{
    InvalidSequence,
    LongShiftConfirmationRequired,
    ConfirmationNotNeeded,
    ConcurrentUpdate,
    InvalidTimeZone,
    InvalidPeriod,
    InvalidAdjustment,
    NoApprover,
    DuplicateAdjustment,
    AdjustmentNotFound,
    AdjustmentNotAllowed,
    AdjustmentAlreadyDecided,
    InvalidSession
}
