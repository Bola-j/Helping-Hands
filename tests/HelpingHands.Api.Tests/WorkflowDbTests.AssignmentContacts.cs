using System.Net;
using System.Text.Json;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task AssignmentContacts_AreVisibleOnlyToStaff()
    {
        var seed = await SeedRequestProgressAsync();
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var referral = await db.Referrals.SingleAsync(item => item.Id == seed.FirstReferralId);
        var email = await db.Users.Where(item => item.Id == fixture.UserIds["RecipientRepresentative"])
            .Select(item => item.Email).SingleAsync();
        db.RecipientMembers.Add(new RecipientMember { RecipientId = referral.RecipientId,
            UserId = fixture.UserIds["RecipientRepresentativeOther"], IsActive = false });
        await db.SaveChangesAsync();
        using var coordinator = await fixture.LoginAsync("Coordinator");
        using var beneficiary = await fixture.LoginAsync("Beneficiary");
        using var representative = await fixture.LoginAsync("RecipientRepresentative");
        var staff = await RequestProgressAsync(coordinator, seed.RequestId, HttpStatusCode.OK);
        var assignment = FindAssignment(staff, seed.FirstReferralId);
        Assert.Equal("Fictional charity 1", assignment.GetProperty("charityName").GetString());
        Assert.Equal(email, Assert.Single(assignment.GetProperty("representativeEmails").EnumerateArray()).GetString());
        var own = await RequestProgressAsync(beneficiary, seed.RequestId, HttpStatusCode.OK);
        var member = await RequestProgressAsync(representative, seed.RequestId, HttpStatusCode.OK);
        Assert.Empty(FindAssignment(own, seed.FirstReferralId).GetProperty("representativeEmails").EnumerateArray());
        Assert.Empty(FindAssignment(member, seed.FirstReferralId).GetProperty("representativeEmails").EnumerateArray());
    }

    private static JsonElement FindAssignment(JsonElement progress, Guid id) =>
        progress.GetProperty("needs").EnumerateArray().SelectMany(need => need.GetProperty("assignments").EnumerateArray())
            .Single(assignment => assignment.GetProperty("id").GetGuid() == id);
}
