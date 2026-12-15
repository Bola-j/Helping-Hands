using HelpingHands.Api.Data;
using HelpingHands.Api.Features.Needs;
using Microsoft.EntityFrameworkCore.Storage;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private static async Task<IResult> SaveThirdPartyIntake(ThirdPartyIntakeInput input, string key, string hash, Guid actor,
        HelpingHandsDbContext db, NeedVersionService versions, IDbContextTransaction tx, CancellationToken ct)
    {
        var beneficiary = new Beneficiary { CreatedByUserId = actor, DisplayName = input.DisplayName!.Trim(), ContactDetails = input.ContactDetails?.Trim(), IsFamily = input.IsFamily, Reference = await db.NextReferenceAsync("BEN", ct) };
        var request = new AssistanceRequest { BeneficiaryId = beneficiary.Id, SubmittedByUserId = actor, Description = input.Description!.Trim(), AuthorityConfirmed = true, SharingAgreed = true, IsMultiNeed = true, Reference = await db.NextReferenceAsync("REQ", ct) };
        db.Beneficiaries.Add(beneficiary);
        db.Requests.Add(request);
        db.ThirdPartyIntakes.Add(new ThirdPartyIntake { RequestId = request.Id, SubmitterId = actor, OriginalBeneficiaryId = beneficiary.Id, IdempotencyKey = key, PayloadHash = hash, PriorHelpDescription = string.IsNullOrWhiteSpace(input.PriorHelpDescription) ? null : input.PriorHelpDescription.Trim(), PriorHelpQuantity = input.PriorHelpQuantity, PriorHelpDate = input.PriorHelpDate });
        db.DecisionHistory.Add(new DecisionHistory { RequestId = request.Id, ActorUserId = actor, Action = "Submitted" });
        await db.SaveChangesAsync(ct);
        var result = await versions.AddNeedsAsync(request.Id, input.Needs!.Select(x => x!).ToList(), ct);
        if (result != NeedCreationResult.Created) return result == NeedCreationResult.StaleSelection ? Conflict("A selected standard is no longer current.") : Bad("Invalid needs.");
        await tx.CommitAsync(ct);
        return Results.Created($"/api/v1/requester/intakes/{request.Id}", new { request.Id, request.Reference });
    }
}
