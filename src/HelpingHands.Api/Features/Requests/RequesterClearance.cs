using System.Security.Claims;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    public sealed record RequesterClearanceInput(bool Cleared, Guid Version);

    private static async Task<IResult> SetRequesterClearance(Guid id, RequesterClearanceInput input, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!Coordinator(user)) return Results.Forbid();
        var requestId = await (from file in db.EvidenceAttachments.AsNoTracking() join outcome in db.Outcomes.AsNoTracking() on file.OutcomeId equals outcome.Id
            join referral in db.Referrals.AsNoTracking() on outcome.ReferralId equals referral.Id where file.Id == id select (Guid?)referral.RequestId).SingleOrDefaultAsync(ct);
        if (requestId is null) return Results.NotFound();
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        var request = await LockRequest(db, requestId.Value, ct);
        if (request is null || !await db.ThirdPartyIntakes.AnyAsync(x => x.RequestId == request.Id, ct)) return Results.NotFound();
        if (request.Version != input.Version) return Conflict("Request changed.");
        var attachment = await db.EvidenceAttachments.SingleAsync(x => x.Id == id, ct);
        attachment.RequesterCleared = input.Cleared;
        request.Version = Guid.NewGuid();
        db.DecisionHistory.Add(new DecisionHistory { RequestId = request.Id, ActorUserId = Actor(user), Action = input.Cleared ? "EvidenceCleared" : "EvidenceClearanceRevoked", Reason = id.ToString() });
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return Results.Ok(new { request.Version });
    }

    private static async Task<IResult> ListRequesterFeedback(Guid id, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!Coordinator(user)) return Results.Forbid();
        if (!await db.ThirdPartyIntakes.AnyAsync(x => x.RequestId == id, ct)) return Results.NotFound();
        return Results.Ok(await db.RequesterFeedback.AsNoTracking().Where(x => x.RequestId == id).OrderBy(x => x.CreatedAt).ToListAsync(ct));
    }
}
