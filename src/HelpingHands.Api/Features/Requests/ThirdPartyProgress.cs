using System.Security.Claims;
using HelpingHands.Api.Data;
using HelpingHands.Api.Features.Needs;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.WebUtilities;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private static async Task<IResult> ListThirdPartyRequests(string? cursor, int? limit, HttpResponse response, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!await CurrentThirdPartyRequester(user, db, ct)) return Results.Forbid();
        if (limit is < 1 or > 100 || !TryRequestCursor(cursor, out var after)) return Bad("Invalid cursor or page size.");
        var actor = Actor(user);
        var query = from intake in db.ThirdPartyIntakes.AsNoTracking() join request in db.Requests.AsNoTracking() on intake.RequestId equals request.Id
            where intake.SubmitterId == actor && request.SubmittedByUserId == actor select request;
        if (after is not null) query = query.Where(request => request.Id.CompareTo(after.Value) > 0);
        var pageSize = limit ?? 25;
        var requests = await query.OrderBy(x => x.Id).Select(request => new { request.Id, request.Reference, request.Status, request.CreatedAt, request.Version }).Take(pageSize + 1).ToListAsync(ct);
        if (requests.Count > pageSize) { requests.RemoveAt(pageSize); response.Headers["X-Next-Cursor"] = WebEncoders.Base64UrlEncode(requests[^1].Id.ToByteArray()); }
        response.Headers.CacheControl = "no-store";
        return Results.Ok(requests);
    }

    private static async Task<IResult> GetThirdPartyProgress(Guid id, ClaimsPrincipal user, HelpingHandsDbContext db, NeedVersionService versions, HttpResponse response, CancellationToken ct)
    {
        if (!await CurrentThirdPartyRequester(user, db, ct)) return Results.NotFound();
        var actor = Actor(user);
        var request = await db.Requests.AsNoTracking().Where(x => x.Id == id && x.SubmittedByUserId == actor && db.ThirdPartyIntakes.Any(t => t.RequestId == id && t.SubmitterId == actor))
            .Select(x => new { x.Id, x.Reference, x.Status, x.Description, x.Version }).SingleOrDefaultAsync(ct);
        if (request is null) return Results.NotFound();
        response.Headers.CacheControl = "no-store";
        var needs = (await versions.GetRecordedNeedsAsync(id, ct)).Select(x => new { x.Id, x.ServiceName, x.StandardName, x.Quantity, x.Status });
        var priorHelp = await db.ThirdPartyIntakes.AsNoTracking().Where(x => x.RequestId == id && x.SubmitterId == actor)
            .Select(x => new { x.PriorHelpDescription, x.PriorHelpQuantity, x.PriorHelpDate }).SingleAsync(ct);
        var priorHelpFiles = await db.PriorHelpAttachments.AsNoTracking().Where(x => x.RequestId == id)
            .Select(x => new { x.Id, x.OriginalName, x.MediaType, x.SizeBytes }).ToListAsync(ct);
        var reports = await ThirdPartyReports(id, db, ct);
        var outcomeIds = reports.Select(x => x.Id).ToArray();
        var files = await db.EvidenceAttachments.AsNoTracking().Where(x => x.RequesterCleared && outcomeIds.Contains(x.OutcomeId))
            .Select(x => new { x.Id, x.OutcomeId, x.OriginalName, x.MediaType, x.SizeBytes }).ToListAsync(ct);
        var feedback = await db.RequesterFeedback.AsNoTracking().Where(x => x.RequestId == id)
            .Select(x => new { x.Id, x.OutcomeId, x.Choice, x.Reason, x.CreatedAt, x.ResolvedAt }).ToListAsync(ct);
        var history = await db.DecisionHistory.AsNoTracking().Where(x => x.RequestId == id).OrderBy(x => x.OccurredAt)
            .Select(x => new { x.Action, x.OccurredAt }).ToListAsync(ct);
        return Results.Ok(new { request, needs, priorHelp, priorHelpFiles, reports, files, feedback, history });
    }
}
