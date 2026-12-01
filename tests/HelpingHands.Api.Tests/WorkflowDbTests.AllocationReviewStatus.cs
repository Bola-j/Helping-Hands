using System.Net;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Theory]
    [InlineData(false, "InReview")]
    [InlineData(true, "Clarification")]
    public async Task AllocatingAcceptedNeedPreservesOutstandingReview(bool clarify, string expectedStatus)
    {
        var scenario = await PrepareAcceptedNeedAllocationScenarioAsync();
        await ResetSiblingToSubmittedAsync(scenario);
        using var coordinator = await fixture.LoginAsync("Coordinator");
        using var beneficiary = await fixture.LoginAsync("Beneficiary");
        var version = await SplitReferralApiHelpers.RequestVersionAsync(fixture, scenario.RequestId);
        var path = $"/api/v1/requests/{scenario.RequestId}/needs/{scenario.RejectedNeedId}";
        if (clarify)
        {
            using var asked = await WorkflowDbFixture.PostAsync(coordinator, path + "/decisions", new { Decision = "Clarification", Reason = "Please explain", Version = version });
            version = (await WorkflowDbFixture.JsonAsync(asked, HttpStatusCode.OK)).GetProperty("version").GetGuid();
        }
        using var allocation = await WorkflowDbFixture.PostAsync(coordinator, SplitReferralApiHelpers.Path(scenario.RequestId, scenario.NeedId),
            new { Version = version, Allocations = new[] { SplitReferralApiHelpers.Leg(scenario, 1m) } });
        var allocated = await WorkflowDbFixture.JsonAsync(allocation, HttpStatusCode.Created);
        Assert.Equal(expectedStatus, allocated.GetProperty("requestStatus").GetString());
        version = await SplitReferralApiHelpers.RequestVersionAsync(fixture, scenario.RequestId);
        if (clarify)
        {
            using var response = await WorkflowDbFixture.PostAsync(beneficiary, path + "/clarifications", new { Explanation = "Fictional details", Version = version });
            version = (await WorkflowDbFixture.JsonAsync(response, HttpStatusCode.OK)).GetProperty("version").GetGuid();
        }
        using var decision = await WorkflowDbFixture.PostAsync(coordinator, path + "/decisions", new { Decision = "Accepted", Category = "Goods", Version = version });
        var reviewed = await WorkflowDbFixture.JsonAsync(decision, HttpStatusCode.OK);
        Assert.Equal("FullyAccepted", reviewed.GetProperty("status").GetString());
        await SplitReferralApiAssertions.ReferralsAsync(fixture, scenario, 1, 1m);
    }

    private async Task ResetSiblingToSubmittedAsync(AcceptedNeedAllocationScenario scenario)
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var request = await db.Requests.SingleAsync(item => item.Id == scenario.RequestId);
        var sibling = await db.RequestNeeds.SingleAsync(item => item.Id == scenario.RejectedNeedId);
        sibling.Status = "Submitted";
        request.Status = "InReview";
        request.Version = Guid.NewGuid();
        await db.SaveChangesAsync();
    }
}
