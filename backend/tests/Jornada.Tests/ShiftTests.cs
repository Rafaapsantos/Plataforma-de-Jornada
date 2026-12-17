using Jornada.Domain.TimeTracking;

namespace Jornada.Tests;

public class ShiftTests
{
    private static readonly TimeZoneInfo Lisbon = TimeZoneInfo.FindSystemTimeZoneById("Europe/Lisbon");
    private static readonly TimeZoneInfo SaoPaulo = TimeZoneInfo.FindSystemTimeZoneById("America/Sao_Paulo");
    private static readonly DateTime Monday9 = new(2026, 12, 7, 9, 0, 0, DateTimeKind.Utc);

    private static Shift Started() => Shift.Start(Guid.NewGuid(), Monday9, Lisbon);

    private static JourneyError ErrorOf(Action action) =>
        Assert.Throws<JourneyRuleException>(action).Error;

    [Fact]
    public void Worked_time_excludes_breaks()
    {
        var shift = Started();
        shift.Register(TimeEntryType.BreakStart, Monday9.AddHours(3), Lisbon.Id);
        shift.Register(TimeEntryType.BreakEnd, Monday9.AddHours(4), Lisbon.Id);
        shift.Register(TimeEntryType.ClockOut, Monday9.AddHours(9), Lisbon.Id);

        Assert.Equal(ShiftState.Closed, shift.State);
        Assert.Equal(TimeSpan.FromHours(8), shift.Worked(Monday9.AddDays(1)));
    }

    [Theory]
    [InlineData(TimeEntryType.ClockIn)]
    [InlineData(TimeEntryType.BreakEnd)]
    public void Actions_out_of_order_are_refused(TimeEntryType type)
    {
        var shift = Started();

        Assert.Equal(JourneyError.InvalidSequence,
            ErrorOf(() => shift.Register(type, Monday9.AddHours(1), Lisbon.Id)));
    }

    [Fact]
    public void Cannot_clock_out_during_a_break()
    {
        var shift = Started();
        shift.Register(TimeEntryType.BreakStart, Monday9.AddHours(1), Lisbon.Id);

        Assert.Equal(JourneyError.InvalidSequence,
            ErrorOf(() => shift.Register(TimeEntryType.ClockOut, Monday9.AddHours(2), Lisbon.Id)));
    }

    [Fact]
    public void Work_date_is_the_local_day_of_the_clock_in()
    {
        var lateInSaoPaulo = new DateTime(2026, 12, 8, 1, 0, 0, DateTimeKind.Utc);

        var shift = Shift.Start(Guid.NewGuid(), lateInSaoPaulo, SaoPaulo);

        Assert.Equal(new DateOnly(2026, 12, 7), shift.WorkDate);
    }

    [Fact]
    public void Travel_between_time_zones_does_not_distort_the_total()
    {
        var shift = Started();
        shift.Register(TimeEntryType.ClockOut, Monday9.AddHours(10), SaoPaulo.Id);

        Assert.Equal(TimeSpan.FromHours(10), shift.Worked(Monday9.AddDays(1)));
    }

    [Fact]
    public void After_16_hours_nothing_is_registered_without_confirmation()
    {
        var shift = Started();
        var later = Monday9.AddHours(17);

        Assert.True(shift.NeedsConfirmation(later));
        Assert.Equal(JourneyError.LongShiftConfirmationRequired,
            ErrorOf(() => shift.Register(TimeEntryType.ClockOut, later, Lisbon.Id)));
        Assert.True(shift.IsOpen);
    }

    [Fact]
    public void Confirmed_long_shift_stays_open_and_is_asked_again_later()
    {
        var shift = Started();
        shift.ConfirmStillWorking(Monday9.AddHours(17));

        Assert.False(shift.NeedsConfirmation(Monday9.AddHours(30)));
        Assert.True(shift.NeedsConfirmation(Monday9.AddHours(34)));
    }

    [Fact]
    public void Forgotten_clock_out_marks_the_shift_as_incomplete()
    {
        var shift = Started();
        shift.MarkIncomplete(Monday9.AddHours(17));

        Assert.Equal(ShiftState.Incomplete, shift.State);
        Assert.Null(shift.EndedAtUtc);
        Assert.Equal(TimeSpan.Zero, shift.Worked(Monday9.AddDays(3)));
    }

    [Fact]
    public void Incomplete_shift_does_not_count_even_the_segments_already_closed()
    {
        var shift = Started();
        shift.Register(TimeEntryType.BreakStart, Monday9.AddHours(4), Lisbon.Id);
        shift.MarkIncomplete(Monday9.AddHours(17));

        Assert.Equal(ShiftState.Incomplete, shift.State);
        Assert.Equal(TimeSpan.Zero, shift.Worked(Monday9.AddHours(20)));
    }

    [Fact]
    public void Cannot_mark_a_short_shift_as_forgotten()
    {
        var shift = Started();

        Assert.Equal(JourneyError.ConfirmationNotNeeded,
            ErrorOf(() => shift.MarkIncomplete(Monday9.AddHours(2))));
    }
}
