using System.Net;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("not-an-email")]
    [InlineData("person@invalid")]
    public async Task BeneficiarySignup_RejectsInvalidEmailWithoutCreatingRecords(string email)
    {
        var name = $"Invalid beneficiary {Guid.NewGuid():N}";
        using var client = fixture.Client();
        using var response = await WorkflowDbFixture.RegisterBeneficiaryAsync(client, name, email, $"{Guid.NewGuid():N}Aa1!");
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var scope = fixture.Factory.Services.CreateScope();
        var database = scope.ServiceProvider.GetRequiredService<HelpingHands.Api.Data.HelpingHandsDbContext>();
        Assert.False(await database.Users.AnyAsync(user => user.Email == email));
        Assert.False(await database.Users.AnyAsync(user => user.DisplayName == name));
        Assert.False(await database.Beneficiaries.AnyAsync(item => item.DisplayName == name));
    }
}
