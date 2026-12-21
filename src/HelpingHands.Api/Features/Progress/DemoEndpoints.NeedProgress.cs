using HelpingHands.Api.Data;
using HelpingHands.Api.Features.Needs;
using HelpingHands.Api.Features.Progress;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private sealed record EvidenceAttachmentRow(Guid OutcomeId, EvidenceAttachmentProgressView Evidence);

    private static async Task<IReadOnlyList<NeedProgressView>> NeedProgressAsync(HelpingHandsDbContext database,
        AssistanceRequest request, IReadOnlyList<Referral> referrals, NeedVersionService versions, bool includeEvidence,
        CancellationToken cancellationToken)
    {
        var referralIds = referrals.Select(item => item.Id).ToArray();
        var outcomes = await database.Outcomes.AsNoTracking().Where(item => referralIds.Contains(item.ReferralId)).ToListAsync(cancellationToken);
        var outcomeIds = outcomes.Select(item => item.Id).ToArray();
        List<EvidenceAttachmentRow> evidenceRows = includeEvidence
            ? await database.EvidenceAttachments.AsNoTracking()
                .Where(item => outcomeIds.Contains(item.OutcomeId))
                .OrderBy(item => item.UploadedAt)
                .Select(item => new EvidenceAttachmentRow(item.OutcomeId, new EvidenceAttachmentProgressView(item.Id,
                    item.OriginalName, item.MediaType, item.SizeBytes, item.UploadedAt)))
                .ToListAsync(cancellationToken)
            : [];
        var evidenceByOutcome = evidenceRows.GroupBy(item => item.OutcomeId)
            .ToDictionary(group => group.Key, group => (IReadOnlyList<EvidenceAttachmentProgressView>)group
                .Select(item => item.Evidence).ToList());
        var disputed = await database.RequesterFeedback.AsNoTracking().Where(item => item.RequestId == request.Id && item.Choice == "Disputed" && item.ResolvedAt == null).Select(item => item.OutcomeId).ToArrayAsync(cancellationToken);
        var accepted = outcomes.Where(item => item.Status == "Accepted" && !disputed.Contains(item.Id)).GroupBy(item => item.ReferralId)
            .ToDictionary(group => group.Key, group => group.Sum(item => item.ReportedQuantity));
        var outcomesByReferral = outcomes.GroupBy(item => item.ReferralId).ToDictionary(group => group.Key,
            group => (IReadOnlyList<OutcomeProgressView>)group.Select(item => new OutcomeProgressView(item.Id, item.Reference,
                item.ReportedQuantity, item.Description, disputed.Contains(item.Id) ? "Disputed" : item.Status, item.SubmittedAt, item.Version,
                evidenceByOutcome.GetValueOrDefault(item.Id) ?? [])).ToList());
        var contacts = await AssignmentContactsAsync(database, referrals, includeEvidence, cancellationToken);
        var needs = request.IsMultiNeed ? await versions.GetRecordedNeedsAsync(request.Id, cancellationToken) : [];
        var view = needs.Select(item => BuildNeedProgressView(item.Id, item.ServiceName, item.StandardName, item.Quantity,
            item.Status, referrals.Where(referral => referral.NeedId == item.Id), accepted, outcomesByReferral, contacts)).ToList();
        if (!request.IsMultiNeed)
            view.Add(BuildNeedProgressView(null, request.Category, request.Unit, request.RequiredQuantity ?? 0m,
                request.Status, referrals, accepted, outcomesByReferral, contacts));
        return view;
    }

    private static NeedProgressView BuildNeedProgressView(Guid? needId, string? service, string? standard, decimal quantity,
        string status, IEnumerable<Referral> referralRows, IReadOnlyDictionary<Guid, decimal> accepted,
        IReadOnlyDictionary<Guid, IReadOnlyList<OutcomeProgressView>> outcomes,
        IReadOnlyDictionary<Guid, AssignmentContact> contacts)
    {
        var assignments = referralRows.Select(item => new AssignmentProgressView(item.Id, item.Reference, item.ScopeDescription,
            item.AssignedQuantity, accepted.GetValueOrDefault(item.Id), (outcomes.GetValueOrDefault(item.Id) ?? []).Any(outcome => outcome.Status == "Disputed") ? "Disputed" : item.Status,
            outcomes.GetValueOrDefault(item.Id) ?? [], contacts.GetValueOrDefault(item.RecipientId)?.Name,
            contacts.GetValueOrDefault(item.RecipientId)?.Emails ?? [])).ToList();
        var assigned = assignments.Sum(item => item.AssignedQuantity);
        var fulfilled = assignments.Sum(item => item.AcceptedQuantity);
        return new NeedProgressView(needId, service, standard, quantity, status, assigned, fulfilled,
            Math.Max(0m, quantity - fulfilled), assignments);
    }
}
