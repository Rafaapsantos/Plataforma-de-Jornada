using Jornada.Domain.TimeTracking;

namespace Jornada.Api;

public static class JourneyProblems
{
    public static int StatusOf(JourneyError error) => error switch
    {
        JourneyError.InvalidTimeZone => StatusCodes.Status400BadRequest,
        JourneyError.InvalidPeriod => StatusCodes.Status400BadRequest,
        JourneyError.InvalidAdjustment => StatusCodes.Status400BadRequest,
        JourneyError.InvalidSession => StatusCodes.Status401Unauthorized,
        JourneyError.AdjustmentNotAllowed => StatusCodes.Status403Forbidden,
        JourneyError.AdjustmentNotFound => StatusCodes.Status404NotFound,
        JourneyError.InvalidSequence => StatusCodes.Status409Conflict,
        JourneyError.LongShiftConfirmationRequired => StatusCodes.Status409Conflict,
        JourneyError.ConfirmationNotNeeded => StatusCodes.Status409Conflict,
        JourneyError.ConcurrentUpdate => StatusCodes.Status409Conflict,
        JourneyError.DuplicateAdjustment => StatusCodes.Status409Conflict,
        JourneyError.AdjustmentAlreadyDecided => StatusCodes.Status409Conflict,
        JourneyError.NoApprover => StatusCodes.Status422UnprocessableEntity,
        _ => StatusCodes.Status500InternalServerError
    };

    public static string TitleOf(JourneyError error) => error switch
    {
        JourneyError.InvalidSequence => "Ação fora de ordem.",
        JourneyError.LongShiftConfirmationRequired => "A jornada longa precisa de confirmação.",
        JourneyError.ConfirmationNotNeeded => "Não há confirmação pendente.",
        JourneyError.ConcurrentUpdate => "A jornada foi alterada por outro pedido.",
        JourneyError.InvalidTimeZone => "Fuso horário inválido.",
        JourneyError.InvalidPeriod => "Período inválido.",
        JourneyError.InvalidAdjustment => "Pedido de ajuste inválido.",
        JourneyError.NoApprover => "Não há gestor para aprovar o pedido.",
        JourneyError.DuplicateAdjustment => "Já existe um pedido pendente para este registro.",
        JourneyError.AdjustmentNotFound => "Pedido ou jornada não encontrado.",
        JourneyError.AdjustmentNotAllowed => "Sem permissão para este pedido.",
        JourneyError.AdjustmentAlreadyDecided => "O pedido já foi decidido.",
        JourneyError.InvalidSession => "Sessão inválida.",
        _ => "Erro inesperado."
    };
}
