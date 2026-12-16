using System.Net;
using HelpingHands.Api.Data;
using HelpingHands.Api.Features.Referrals;
using HelpingHands.Api.Storage;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task ThirdPartyDispute_ReopensBlocksClosureAndCoordinatorCanUpholdAndCloseAgain()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var (_, _, _, standard) = await PublishedCatalogAsync(db);
        using var requester = await fixture.LoginAsync("ThirdPartyRequester");
        using var created = await PostIntakeAsync(requester, Guid.NewGuid().ToString(), IntakeBody(standard.Id, "Fictional need"));
        var receipt = await WorkflowDbFixture.JsonAsync(created, HttpStatusCode.Created);
        var requestId = receipt.GetProperty("id").GetGuid();
        var request = await db.Requests.SingleAsync(x => x.Id == requestId);
        var need = await db.RequestNeeds.SingleAsync(x => x.RequestId == requestId);
        var recipient = new Recipient { Reference = await db.NextReferenceAsync("REC"), DisplayName = "Fictional charity", ContactDetails = "fictional@example.test", ApprovalStatus = "Approved", Active = true };
        var referral = new Referral { Reference = await db.NextReferenceAsync("REF"), RequestId = requestId, NeedId = need.Id, RecipientId = recipient.Id, AssignedQuantity = 2, ScopeDescription = "Fictional", Status = "Completed", CreatedByUserId = fixture.UserIds["Coordinator"] };
        var outcome = new Outcome { Reference = await db.NextReferenceAsync("OUT"), ReferralId = referral.Id, ReportedByUserId = fixture.UserIds["Coordinator"], ReportedQuantity = 2, Description = "Fictional report", Status = "Accepted" };
        var storage = scope.ServiceProvider.GetRequiredService<IEvidenceStorage>();
        await using var contents = new MemoryStream("%PDF-1.4\nfictional\n%%EOF"u8.ToArray());
        var staged = await storage.StageAsync(contents, "application/pdf", CancellationToken.None);
        var key = await storage.PromoteAsync(staged, CancellationToken.None);
        var evidence = new EvidenceAttachment { OutcomeId = outcome.Id, StorageKey = key, OriginalName = "report.pdf", MediaType = "application/pdf", SizeBytes = contents.Length, UploadedByUserId = fixture.UserIds["Coordinator"] };
        request.Status = "Completed";
        need.Status = "Accepted";
        db.AddRange(recipient, referral, outcome, evidence, new DecisionHistory { RequestId = requestId, ActorUserId = fixture.UserIds["Coordinator"], Action = "RequestClosed" });
        await db.SaveChangesAsync();
        using var coordinator = await fixture.LoginAsync("Coordinator");
        using var hidden = await requester.GetAsync($"/api/v1/attachments/{evidence.Id}/content");
        Assert.Equal(HttpStatusCode.NotFound, hidden.StatusCode);
        using var clear = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/coordinator/attachments/{evidence.Id}/requester-clearance", new { Cleared = true, request.Version });
        var cleared = await WorkflowDbFixture.JsonAsync(clear, HttpStatusCode.OK);
        using var progress = await requester.GetAsync($"/api/v1/requester/requests/{requestId}/progress");
        var view = await WorkflowDbFixture.JsonAsync(progress, HttpStatusCode.OK);
        Assert.Single(view.GetProperty("files").EnumerateArray());
        using var visible = await requester.GetAsync($"/api/v1/attachments/{evidence.Id}/content");
        Assert.Equal(HttpStatusCode.OK, visible.StatusCode);
        using var revoke = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/coordinator/attachments/{evidence.Id}/requester-clearance", new { Cleared = false, Version = cleared.GetProperty("version").GetGuid() });
        var revoked = await WorkflowDbFixture.JsonAsync(revoke, HttpStatusCode.OK);
        using var hiddenAgain = await requester.GetAsync($"/api/v1/attachments/{evidence.Id}/content");
        Assert.Equal(HttpStatusCode.NotFound, hiddenAgain.StatusCode);
        using var disputed = await WorkflowDbFixture.PostAsync(requester, $"/api/v1/requester/intakes/{requestId}/outcomes/{outcome.Id}/feedback", new { Choice = "Disputed", Reason = "Fictional disagreement", Version = revoked.GetProperty("version").GetGuid() });
        var feedback = await WorkflowDbFixture.JsonAsync(disputed, HttpStatusCode.Created);
        var feedbackId = feedback.GetProperty("id").GetGuid();
        var newVersion = feedback.GetProperty("version").GetGuid();
        Assert.Equal("Open", await db.Requests.AsNoTracking().Where(x => x.Id == requestId).Select(x => x.Status).SingleAsync());
        using var openProgress = await requester.GetAsync($"/api/v1/requester/requests/{requestId}/progress");
        var openView = await WorkflowDbFixture.JsonAsync(openProgress, HttpStatusCode.OK);
        Assert.True(openView.GetProperty("reports")[0].GetProperty("hasOpenDispute").GetBoolean());
        using var staffProgress = await coordinator.GetAsync($"/api/v1/requests/{requestId}/progress");
        var staffView = await WorkflowDbFixture.JsonAsync(staffProgress, HttpStatusCode.OK);
        var assignment = staffView.GetProperty("needs")[0].GetProperty("assignments")[0];
        Assert.Equal("Disputed", assignment.GetProperty("status").GetString());
        Assert.Equal(0m, assignment.GetProperty("acceptedQuantity").GetDecimal());
        var allocator = scope.ServiceProvider.GetRequiredService<SplitReferralAllocationService>();
        var allocation = await allocator.AllocateSplitAsync(new SplitReferralAllocationRequest(requestId, need.Id, fixture.UserIds["Coordinator"],
            [new(recipient.Id, Guid.NewGuid(), standard.Id, 1, "Fictional")], newVersion));
        Assert.False(allocation.Succeeded);
        Assert.Equal("Disputed", allocation.ErrorCode);
        var another = new Outcome { Reference = await db.NextReferenceAsync("OUT"), ReferralId = referral.Id, ReportedByUserId = fixture.UserIds["Coordinator"], ReportedQuantity = 1, Description = "Another fictional report", Status = "Submitted" };
        db.Outcomes.Add(another);
        await db.SaveChangesAsync();
        using var blockedAcceptance = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/outcomes/{another.Id}/reviews", new { Decision = "Accepted", Reason = (string?)null, another.Version });
        Assert.Equal(HttpStatusCode.Conflict, blockedAcceptance.StatusCode);
        using var deniedResolution = await WorkflowDbFixture.PostAsync(requester, $"/api/v1/coordinator/feedback/{feedbackId}/uphold", new { Reason = "Reviewed", Version = newVersion });
        Assert.Equal(HttpStatusCode.Forbidden, deniedResolution.StatusCode);
        using var blocked = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/requests/{requestId}/closure", new { Version = newVersion });
        Assert.Equal(HttpStatusCode.Conflict, blocked.StatusCode);
        using var uphold = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/coordinator/feedback/{feedbackId}/uphold", new { Reason = "Reviewed", Version = newVersion });
        var resolved = await WorkflowDbFixture.JsonAsync(uphold, HttpStatusCode.OK);
        using var closed = await WorkflowDbFixture.PostAsync(coordinator, $"/api/v1/requests/{requestId}/closure", new { Version = resolved.GetProperty("version").GetGuid() });
        Assert.Equal(HttpStatusCode.NoContent, closed.StatusCode);
        Assert.Equal(2, await db.DecisionHistory.CountAsync(x => x.RequestId == requestId && x.Action == "RequestClosed"));
        var closedVersion = await db.Requests.AsNoTracking().Where(x => x.Id == requestId).Select(x => x.Version).SingleAsync();
        using var confirmed = await WorkflowDbFixture.PostAsync(requester, $"/api/v1/requester/intakes/{requestId}/outcomes/{outcome.Id}/feedback", new { Choice = "Confirmed", Reason = (string?)null, Version = closedVersion });
        Assert.Equal(HttpStatusCode.Created, confirmed.StatusCode);
        Assert.Equal("Completed", await db.Requests.AsNoTracking().Where(x => x.Id == requestId).Select(x => x.Status).SingleAsync());
    }
}
