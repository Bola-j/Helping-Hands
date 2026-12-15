using System.Security.Claims;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    public sealed record BeneficiaryLinkInput(Guid BeneficiaryId, Guid Version, string? Reason);

    private static async Task<IResult> ReviewThirdPartyIntake(Guid id, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!Coordinator(user)) return Results.Forbid();
        var intake = await db.ThirdPartyIntakes.AsNoTracking().SingleOrDefaultAsync(x => x.RequestId == id, ct);
        if (intake is null) return Results.NotFound();
        var request = await db.Requests.AsNoTracking().SingleAsync(x => x.Id == id, ct);
        var original = await db.Beneficiaries.AsNoTracking().SingleAsync(x => x.Id == intake.OriginalBeneficiaryId, ct);
        var files = await db.PriorHelpAttachments.AsNoTracking().Where(x => x.RequestId == id).Select(x => new { x.Id, x.OriginalName, x.MediaType, x.SizeBytes }).ToListAsync(ct);
        return Results.Ok(new { request.Id, request.Reference, request.Version, request.BeneficiaryId,
            originalCase = new { original.Id, original.DisplayName, original.ContactDetails, original.IsFamily },
            intake.PriorHelpDescription, intake.PriorHelpQuantity, intake.PriorHelpDate, files });
    }

    private static async Task<IResult> LinkThirdPartyBeneficiary(Guid id, BeneficiaryLinkInput input, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        if (!Coordinator(user)) return Results.Forbid();
        if (input.BeneficiaryId == Guid.Empty || Blank(input.Reason, 1000)) return Bad("Beneficiary and reason are required.");
        await using var transaction = await db.Database.BeginTransactionAsync(ct);
        var request = await LockRequest(db, id, ct);
        if (request is null || !await db.ThirdPartyIntakes.AnyAsync(x => x.RequestId == id, ct)) return Results.NotFound();
        if (request.Version != input.Version || request.Status != "Submitted") return Conflict("Request changed or can no longer be linked.");
        if (!await db.Beneficiaries.AnyAsync(x => x.Id == input.BeneficiaryId, ct)) return Results.NotFound();
        var previous = request.BeneficiaryId;
        request.BeneficiaryId = input.BeneficiaryId;
        request.Version = Guid.NewGuid();
        db.DecisionHistory.Add(new DecisionHistory { RequestId = id, ActorUserId = Actor(user), Action = "BeneficiaryLinked", Reason = $"{previous} -> {input.BeneficiaryId}: {input.Reason!.Trim()}" });
        await db.SaveChangesAsync(ct);
        await transaction.CommitAsync(ct);
        return Results.Ok(new { request.Id, request.Version });
    }
}
