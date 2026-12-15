using System.Security.Claims;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private static Task<bool> CurrentThirdPartyRequester(ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct) =>
        !user.IsInRole("ThirdPartyRequester") ? Task.FromResult(false) :
        (from membership in db.UserRoles join role in db.Roles on membership.RoleId equals role.Id
         join account in db.Users on membership.UserId equals account.Id
         where membership.UserId == Actor(user) && role.NormalizedName == "THIRDPARTYREQUESTER" && account.AccountStatus == "Active"
         select membership.Id).AnyAsync(ct);
}
