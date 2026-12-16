using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task ThirdPartyDuplicateReview_OnlyCoordinatorLinksAndPreservesOriginalCase()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var (_, _, _, standard) = await PublishedCatalogAsync(db);
        using var requester = await fixture.LoginAsync("ThirdPartyRequester");
        using var created = await PostIntakeAsync(requester, Guid.NewGuid().ToString(), IntakeBody(standard.Id, "Fictional need"));
        var receipt = await WorkflowDbFixture.JsonAsync(created, HttpStatusCode.Created);
        var id = receipt.GetProperty("id").GetGuid();
        var intake = await db.ThirdPartyIntakes.AsNoTracking().SingleAsync(x => x.RequestId == id);
        var (beneficiaryClient, targetId) = await RegisterSelfBeneficiaryAsync();
        using var beneficiary = beneficiaryClient;
        using var coordinator = await fixture.LoginAsync("Coordinator");
        using var review = await coordinator.GetAsync($"/api/v1/coordinator/intakes/{id}");
        var details = await WorkflowDbFixture.JsonAsync(review, HttpStatusCode.OK);
        var version = details.GetProperty("version").GetGuid();
        var input = new { BeneficiaryId = targetId, Version = version, Reason = "Duplicate verified" };
        using var denied = await WorkflowDbFixture.PostAsync(requester, $"/api/v1/coordinator/intakes/{id}/beneficiary-link", input);
        Assert.Equal(HttpStatusCode.Forbidden, denied.StatusCode);
        using var linked = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/coordinator/intakes/{id}/beneficiary-link", input);
        Assert.Equal(HttpStatusCode.OK, linked.StatusCode);
        using var stale = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/coordinator/intakes/{id}/beneficiary-link", input);
        Assert.Equal(HttpStatusCode.Conflict, stale.StatusCode);
        Assert.Equal(targetId, await db.Requests.Where(x => x.Id == id).Select(x => x.BeneficiaryId).SingleAsync());
        Assert.Equal(HttpStatusCode.NotFound, (await beneficiary.GetAsync($"/api/v1/requests/{id}")).StatusCode);
        Assert.True(await db.Beneficiaries.AnyAsync(x => x.Id == intake.OriginalBeneficiaryId));
        Assert.True(await db.DecisionHistory.AnyAsync(x => x.RequestId == id && x.Action == "BeneficiaryLinked"));
    }
}
