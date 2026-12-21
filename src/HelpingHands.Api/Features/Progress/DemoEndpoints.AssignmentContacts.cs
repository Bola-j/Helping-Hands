using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private sealed record AssignmentContact(string Name, IReadOnlyList<string> Emails);

    private static async Task<IReadOnlyDictionary<Guid, AssignmentContact>> AssignmentContactsAsync(
        HelpingHandsDbContext database, IReadOnlyList<Referral> referrals, bool includeEmails,
        CancellationToken cancellationToken)
    {
        var ids = referrals.Select(item => item.RecipientId).Distinct().ToArray();
        var charities = await database.Recipients.AsNoTracking()
            .Where(item => ids.Contains(item.Id) && item.RecipientType == "Charity")
            .Select(item => new { item.Id, item.DisplayName }).ToListAsync(cancellationToken);
        var emails = includeEmails ? await RepresentativeEmailsAsync(database, ids, cancellationToken) : [];
        return charities.ToDictionary(item => item.Id, item => new AssignmentContact(item.DisplayName,
            emails.GetValueOrDefault(item.Id) ?? []));
    }

    private static async Task<Dictionary<Guid, IReadOnlyList<string>>> RepresentativeEmailsAsync(
        HelpingHandsDbContext database, Guid[] ids, CancellationToken cancellationToken)
    {
        var rows = await (from member in database.RecipientMembers.AsNoTracking()
            join user in database.Users.AsNoTracking() on member.UserId equals user.Id
            where ids.Contains(member.RecipientId) && member.IsActive && user.AccountStatus == "Active"
                && user.Email != null && user.Email != ""
                && database.UserRoles.Any(link => link.UserId == user.Id && database.Roles.Any(
                    role => role.Id == link.RoleId && role.NormalizedName == "RECIPIENTREPRESENTATIVE"))
            select new { member.RecipientId, Email = user.Email! }).ToListAsync(cancellationToken);
        return rows.GroupBy(item => item.RecipientId).ToDictionary(group => group.Key,
            group => (IReadOnlyList<string>)group.Select(item => item.Email).Distinct()
                .OrderBy(email => email).ToList());
    }
}
