using System.Security.Claims;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private static async Task<AttachmentDownload?> FindApplicationDownloadAsync(ApplicationAttachment attachment,
        ClaimsPrincipal user, HelpingHandsDbContext database, CancellationToken cancellationToken)
    {
        if (!Staff(user) && !await Member(database, attachment.RecipientId, Actor(user), cancellationToken))
            return null;
        return new AttachmentDownload(attachment.StorageKey, attachment.OriginalName, attachment.MediaType);
    }

    private static async Task<AttachmentDownload?> FindEvidenceDownloadAsync(Guid attachmentId, ClaimsPrincipal user,
        HelpingHandsDbContext database, CancellationToken cancellationToken)
    {
        var attachment = await database.EvidenceAttachments.AsNoTracking()
            .SingleOrDefaultAsync(x => x.Id == attachmentId, cancellationToken);
        if (attachment is null) return null;
        var requesterAllowed = attachment.RequesterCleared && await CurrentThirdPartyRequester(user, database, cancellationToken) &&
            await (from outcome in database.Outcomes join referral in database.Referrals on outcome.ReferralId equals referral.Id
                   join request in database.Requests on referral.RequestId equals request.Id
                   join recipient in database.Recipients on referral.RecipientId equals recipient.Id
                   join intake in database.ThirdPartyIntakes on request.Id equals intake.RequestId
                   where outcome.Id == attachment.OutcomeId && outcome.Status != "Draft" && recipient.ApprovalStatus == "Approved" && request.SubmittedByUserId == Actor(user) && intake.SubmitterId == Actor(user)
                   select outcome.Id).AnyAsync(cancellationToken);
        if (!requesterAllowed && !await VisibleOutcomes(database, user).AnyAsync(x => x.Id == attachment.OutcomeId, cancellationToken))
            return null;
        return new AttachmentDownload(attachment.StorageKey, attachment.OriginalName, attachment.MediaType);
    }
}
