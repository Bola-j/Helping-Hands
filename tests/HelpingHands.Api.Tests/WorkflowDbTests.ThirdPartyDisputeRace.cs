using System.Net;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task ThirdPartyDispute_ConcurrentClosureAndDisputeSerialize()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var actor = fixture.UserIds["ThirdPartyRequester"];
        var staff = fixture.UserIds["Coordinator"];
        var beneficiary = new Beneficiary { CreatedByUserId = actor, DisplayName = "Fictional", Reference = await db.NextReferenceAsync("BEN") };
        var request = new AssistanceRequest { BeneficiaryId = beneficiary.Id, SubmittedByUserId = actor, Reference = await db.NextReferenceAsync("REQ"), Description = "Fictional", AuthorityConfirmed = true, SharingAgreed = true, Status = "Open", RequiredQuantity = 1, Category = "Goods", Unit = "unit" };
        var intake = new ThirdPartyIntake { RequestId = request.Id, OriginalBeneficiaryId = beneficiary.Id, SubmitterId = actor, IdempotencyKey = Guid.NewGuid().ToString(), PayloadHash = "fictional" };
        var recipient = new Recipient { Reference = await db.NextReferenceAsync("REC"), DisplayName = "Fictional", ContactDetails = "fictional@example.test", ApprovalStatus = "Approved", Active = true };
        var referral = new Referral { RequestId = request.Id, RecipientId = recipient.Id, Reference = await db.NextReferenceAsync("REF"), AssignedQuantity = 1, ScopeDescription = "Fictional", CreatedByUserId = staff };
        var outcome = new Outcome { ReferralId = referral.Id, ReportedByUserId = staff, Reference = await db.NextReferenceAsync("OUT"), ReportedQuantity = 1, Description = "Fictional", Status = "Accepted" };
        db.AddRange(beneficiary, request, intake, recipient, referral, outcome);
        await db.SaveChangesAsync();
        using var requester = await fixture.LoginAsync("ThirdPartyRequester");
        using var coordinator = await fixture.LoginAsync("Coordinator");
        var results = await Task.WhenAll(
            WorkflowDbFixture.PostAsync(requester, $"/api/v1/requester/intakes/{request.Id}/outcomes/{outcome.Id}/feedback", new { Choice = "Disputed", Reason = "Fictional", request.Version }),
            WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/requests/{request.Id}/closure", new { request.Version }));
        using var dispute = results[0];
        using var closure = results[1];
        Assert.True((dispute.StatusCode == HttpStatusCode.Created && closure.StatusCode == HttpStatusCode.Conflict) ||
                    (dispute.StatusCode == HttpStatusCode.Conflict && closure.StatusCode == HttpStatusCode.NoContent));
        var open = await db.RequesterFeedback.AsNoTracking().AnyAsync(x => x.RequestId == request.Id && x.Choice == "Disputed" && x.ResolvedAt == null);
        var status = await db.Requests.AsNoTracking().Where(x => x.Id == request.Id).Select(x => x.Status).SingleAsync();
        Assert.False(open && status == "Completed");
    }
}
