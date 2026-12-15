using System.Data;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using HelpingHands.Api.Data;
using HelpingHands.Api.Features.Needs;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private static void MapThirdPartyIntakeRoutes(this RouteGroupBuilder api)
    {
        api.MapPost("/requester/intakes", CreateThirdPartyIntake).RequireAuthorization();
        api.MapPost("/requester/intakes/{id:guid}/prior-help-attachments", UploadPriorHelp).RequireAuthorization();
        api.MapGet("/prior-help-attachments/{id:guid}/content", DownloadPriorHelp).RequireAuthorization();
        api.MapGet("/requester/intakes/{id:guid}", GetThirdPartyIntake).RequireAuthorization();
        api.MapGet("/requester/requests", ListThirdPartyRequests).RequireAuthorization();
        api.MapGet("/requester/requests/{id:guid}/progress", GetThirdPartyProgress).RequireAuthorization();
        api.MapGet("/coordinator/intakes/{id:guid}/feedback", ListRequesterFeedback).RequireAuthorization();
        api.MapPost("/coordinator/attachments/{id:guid}/requester-clearance", SetRequesterClearance).RequireAuthorization();
        api.MapGet("/coordinator/intakes/{id:guid}", ReviewThirdPartyIntake).RequireAuthorization();
        api.MapPost("/coordinator/intakes/{id:guid}/beneficiary-link", LinkThirdPartyBeneficiary).RequireAuthorization();
        api.MapPost("/requester/intakes/{id:guid}/outcomes/{outcomeId:guid}/feedback", CreateRequesterFeedback).RequireAuthorization();
        api.MapPost("/coordinator/feedback/{feedbackId:guid}/uphold", UpholdRequesterDispute).RequireAuthorization();
    }

    private static async Task<IResult> GetThirdPartyIntake(Guid id, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!await CurrentThirdPartyRequester(user, db, ct)) return Results.NotFound();
        var actor = Actor(user);
        var request = await db.Requests.AsNoTracking().Where(x => x.Id == id && x.SubmittedByUserId == actor &&
            db.ThirdPartyIntakes.Any(intake => intake.RequestId == x.Id && intake.SubmitterId == actor))
            .Select(x => new { x.Id, x.Reference }).SingleOrDefaultAsync(ct);
        return request is null ? Results.NotFound() : Results.Ok(request);
    }

    private static async Task<IResult> CreateThirdPartyIntake(ThirdPartyIntakeInput input, HttpRequest http, ClaimsPrincipal user,
        HelpingHandsDbContext db, NeedVersionService versions, CancellationToken ct)
    {
        if (!await CurrentThirdPartyRequester(user, db, ct)) return Results.Forbid();
        var key = http.Headers["Idempotency-Key"].ToString();
        if (!ValidIntake(input, key)) return Bad("Valid intake, confirmations and idempotency key are required.");
        var actor = Actor(user);
        var hash = Convert.ToHexString(SHA256.HashData(JsonSerializer.SerializeToUtf8Bytes(input)));
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        await db.Database.ExecuteSqlInterpolatedAsync($"SELECT pg_advisory_xact_lock(hashtextextended({actor.ToString() + ":" + key}, 0))", ct);
        var existing = await db.ThirdPartyIntakes.SingleOrDefaultAsync(x => x.SubmitterId == actor && x.IdempotencyKey == key, ct);
        if (existing is not null) return await ExistingIntake(existing, hash, db, ct);
        return await SaveThirdPartyIntake(input, key, hash, actor, db, versions, tx, ct);
    }

    private static bool ValidIntake(ThirdPartyIntakeInput input, string key) =>
        !string.IsNullOrWhiteSpace(key) && key.Length <= 128 && !Blank(input.DisplayName, 200) &&
        (input.ContactDetails?.Length ?? 0) <= 500 && !Blank(input.Description, 4000) && input.AuthorityConfirmed && input.SharingAgreed &&
        input.Needs is { Count: > 0 and <= 50 } && input.Needs.All(x => x is not null) &&
        (input.PriorHelpDescription?.Length ?? 0) <= 4000 &&
        (input.PriorHelpQuantity is null || input.PriorHelpQuantity > 0 && input.PriorHelpQuantity < 1_000_000_000_000_000m && decimal.Round(input.PriorHelpQuantity.Value, 3) == input.PriorHelpQuantity) &&
        ((input.PriorHelpQuantity is null && input.PriorHelpDate is null) || !string.IsNullOrWhiteSpace(input.PriorHelpDescription));

    private static async Task<IResult> ExistingIntake(ThirdPartyIntake intake, string hash, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (intake.PayloadHash != hash) return Conflict("Idempotency key was already used for a different submission.");
        var request = await db.Requests.AsNoTracking().SingleAsync(x => x.Id == intake.RequestId, ct);
        return Results.Created($"/api/v1/requester/intakes/{request.Id}", new { request.Id, request.Reference });
    }
}
