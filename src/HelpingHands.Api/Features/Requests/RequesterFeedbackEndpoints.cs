using System.Security.Claims;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    public sealed record RequesterFeedbackInput(string? Choice, string? Reason, Guid Version);
    public sealed record DisputeResolutionInput(string? Reason, Guid Version);

    private static async Task<IResult> CreateRequesterFeedback(Guid id, Guid outcomeId, RequesterFeedbackInput input,
        ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!await CurrentThirdPartyRequester(user, db, ct)) return Results.NotFound();
        if (input.Choice is not ("Confirmed" or "Disputed") || (input.Reason?.Length ?? 0) > 1000 || input.Choice == "Disputed" && Blank(input.Reason, 1000)) return Bad("Valid feedback and a dispute reason are required.");
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        var request = await LockRequest(db, id, ct);
        if (request is null || request.SubmittedByUserId != Actor(user) || !await db.ThirdPartyIntakes.AnyAsync(x => x.RequestId == id && x.SubmitterId == Actor(user), ct)) return Results.NotFound();
        var outcome = await (from o in db.Outcomes join r in db.Referrals on o.ReferralId equals r.Id join recipient in db.Recipients on r.RecipientId equals recipient.Id where o.Id == outcomeId && r.RequestId == id && o.Status == "Accepted" && recipient.ApprovalStatus == "Approved" select o).SingleOrDefaultAsync(ct);
        if (outcome is null) return Results.NotFound();
        if (request.Version != input.Version || await db.RequesterFeedback.AnyAsync(x => x.OutcomeId == outcomeId && x.Choice == "Disputed" && x.ResolvedAt == null, ct)) return Conflict("Request changed or outcome has an open dispute.");
        var feedback = new RequesterFeedback { RequestId = id, OutcomeId = outcomeId, ActorId = Actor(user), Choice = input.Choice, Reason = input.Reason?.Trim() };
        db.RequesterFeedback.Add(feedback);
        if (feedback.Choice == "Disputed" && request.Status == "Completed") { request.Status = "Open"; db.DecisionHistory.Add(new DecisionHistory { RequestId = id, ActorUserId = Actor(user), Action = "RequestReopened" }); }
        request.Version = Guid.NewGuid();
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return Results.Created($"/api/v1/requester/intakes/{id}", new { feedback.Id, request.Version });
    }

    private static async Task<IResult> UpholdRequesterDispute(Guid feedbackId, DisputeResolutionInput input, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!Coordinator(user)) return Results.Forbid();
        if (Blank(input.Reason, 1000)) return Bad("A resolution reason is required.");
        var existing = await db.RequesterFeedback.AsNoTracking().SingleOrDefaultAsync(x => x.Id == feedbackId, ct);
        if (existing is null) return Results.NotFound();
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        var request = await LockRequest(db, existing.RequestId, ct);
        var feedback = await db.RequesterFeedback.SingleAsync(x => x.Id == feedbackId, ct);
        if (request is null || request.Version != input.Version || feedback.Choice != "Disputed" || feedback.ResolvedAt is not null) return Conflict("Request changed or dispute is resolved.");
        feedback.ResolvedAt = DateTimeOffset.UtcNow;
        feedback.ResolvedById = Actor(user);
        feedback.ResolutionReason = input.Reason!.Trim();
        request.Version = Guid.NewGuid();
        db.DecisionHistory.Add(new DecisionHistory { RequestId = request.Id, ActorUserId = Actor(user), Action = "DisputeUpheld", Reason = feedback.ResolutionReason });
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return Results.Ok(new { feedback.Id, request.Version });
    }

    private static Task<bool> HasOpenDispute(HelpingHandsDbContext db, Guid requestId, CancellationToken ct) =>
        db.RequesterFeedback.AnyAsync(x => x.RequestId == requestId && x.Choice == "Disputed" && x.ResolvedAt == null, ct);
}
