using System.Net;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Theory]
    [InlineData("InReview")]
    [InlineData("Clarification")]
    public async Task OutcomeCanBeReviewedWhileAnotherNeedAwaitsReview(string status)
    {
        var scenario = await CreateMultiNeedClosureScenarioAsync();
        var outcomes = await PrepareReviewLifecycleAsync(scenario, status);
        using var coordinator = await fixture.LoginAsync("Coordinator");
        using var beneficiary = await fixture.LoginAsync("Beneficiary");
        using var early = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/outcomes/{outcomes[0].Id}/reviews", new { Decision = "Accepted", Version = outcomes[0].Version });
        Assert.Equal(HttpStatusCode.OK, early.StatusCode);
        var version = await SplitReferralApiHelpers.RequestVersionAsync(fixture, scenario.RequestId);
        var siblingPath = $"/api/v1/requests/{scenario.RequestId}/needs/{scenario.NeedIds[1]}";
        if (status == "Clarification")
        {
            using var reply = await WorkflowDbFixture.PostAsync(beneficiary, siblingPath + "/clarifications", new { Explanation = "Fictional clarification", Version = version });
            version = (await WorkflowDbFixture.JsonAsync(reply, HttpStatusCode.OK)).GetProperty("version").GetGuid();
        }
        using var decision = await WorkflowDbFixture.PostAsync(coordinator, siblingPath + "/decisions", new { Decision = "Accepted", Category = "Goods", Version = version });
        var reviewed = await WorkflowDbFixture.JsonAsync(decision, HttpStatusCode.OK);
        Assert.Equal("FullyAccepted", reviewed.GetProperty("status").GetString());
        using var later = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/outcomes/{outcomes[1].Id}/reviews", new { Decision = "Accepted", Version = outcomes[1].Version });
        Assert.Equal(HttpStatusCode.OK, later.StatusCode);
        version = await SplitReferralApiHelpers.RequestVersionAsync(fixture, scenario.RequestId);
        using var closed = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/requests/{scenario.RequestId}/closure", new { Version = version });
        Assert.Equal(HttpStatusCode.NoContent, closed.StatusCode);
    }

    private async Task<Outcome[]> PrepareReviewLifecycleAsync(MultiNeedClosureScenario scenario, string status)
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var request = await db.Requests.SingleAsync(item => item.Id == scenario.RequestId);
        var need = await db.RequestNeeds.SingleAsync(item => item.Id == scenario.NeedIds[1]);
        request.Status = status;
        need.Status = status == "Clarification" ? "Clarification" : "Submitted";
        var outcomes = new List<Outcome>();
        foreach (var referralId in scenario.ReferralIds)
            outcomes.Add(new Outcome { ReferralId = referralId, ReportedByUserId = fixture.UserIds["RecipientRepresentative"], Reference = await db.NextReferenceAsync("OUT"), ReportedQuantity = 1m, Description = "Fictional outcome", Status = "Submitted", SubmittedAt = DateTimeOffset.UtcNow });
        db.Outcomes.AddRange(outcomes);
        await db.SaveChangesAsync();
        return outcomes.ToArray();
    }
}
