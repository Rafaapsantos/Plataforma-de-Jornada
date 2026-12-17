using Jornada.Api;
using Jornada.Domain.TimeTracking;
using Microsoft.AspNetCore.Http;

namespace Jornada.Tests;

public class JourneyProblemsTests
{
    public static TheoryData<JourneyError> AllErrors()
    {
        var data = new TheoryData<JourneyError>();
        foreach (var error in Enum.GetValues<JourneyError>())
            data.Add(error);
        return data;
    }

    [Theory]
    [MemberData(nameof(AllErrors))]
    public void Every_error_has_its_own_status_and_title(JourneyError error)
    {
        Assert.NotEqual(StatusCodes.Status500InternalServerError, JourneyProblems.StatusOf(error));
        Assert.NotEqual(JourneyProblems.TitleOf((JourneyError)(-1)), JourneyProblems.TitleOf(error));
    }

    [Fact]
    public void Titles_differ_between_errors()
    {
        var titles = Enum.GetValues<JourneyError>().Select(JourneyProblems.TitleOf).ToList();

        Assert.Equal(titles.Count, titles.Distinct().Count());
    }

    [Theory]
    [InlineData(JourneyError.NoApprover, 422)]
    [InlineData(JourneyError.InvalidSession, 401)]
    [InlineData(JourneyError.AdjustmentNotAllowed, 403)]
    [InlineData(JourneyError.AdjustmentNotFound, 404)]
    [InlineData(JourneyError.DuplicateAdjustment, 409)]
    [InlineData(JourneyError.InvalidAdjustment, 400)]
    public void Status_follows_the_kind_of_problem(JourneyError error, int status)
    {
        Assert.Equal(status, JourneyProblems.StatusOf(error));
    }
}
