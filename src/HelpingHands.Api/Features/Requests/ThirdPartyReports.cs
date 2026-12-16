using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private sealed record ThirdPartyReport(Guid Id, string Reference, string Description, decimal ReportedQuantity,
        string Status, Guid? NeedId, string Organization, bool HasOpenDispute);

    private static Task<List<ThirdPartyReport>> ThirdPartyReports(Guid id, HelpingHandsDbContext db, CancellationToken ct) =>
        (from referral in db.Referrals.AsNoTracking() join recipient in db.Recipients.AsNoTracking() on referral.RecipientId equals recipient.Id
         join outcome in db.Outcomes.AsNoTracking() on referral.Id equals outcome.ReferralId
         where referral.RequestId == id && outcome.Status != "Draft" && recipient.ApprovalStatus == "Approved"
         select new ThirdPartyReport(outcome.Id, outcome.Reference, outcome.Description, outcome.ReportedQuantity, outcome.Status, referral.NeedId,
             recipient.DisplayName, db.RequesterFeedback.Any(x => x.OutcomeId == outcome.Id && x.Choice == "Disputed" && x.ResolvedAt == null))).ToListAsync(ct);
}
