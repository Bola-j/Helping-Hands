using System.Net;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task CharitySignup_RejectsInvalidAccountOrContactEmailWithoutCreatingRecords()
    {
        var cases = new[]
        {
            ($"valid-{Guid.NewGuid():N}@example.test", ""),
            ($"valid-{Guid.NewGuid():N}@example.test", "not-an-email"),
            ("not-an-email", "contact@example.test")
        };
        foreach (var (email, contact) in cases)
            await AssertInvalidCharityEmailAsync(email, contact);
    }

    private async Task AssertInvalidCharityEmailAsync(string email, string contact)
    {
        var name = $"Invalid representative {Guid.NewGuid():N}";
        var organization = $"Invalid charity {Guid.NewGuid():N}";
        using var client = fixture.Client();
        using var response = await WorkflowDbFixture.RegisterCharityAsync(client, name, email, $"{Guid.NewGuid():N}Aa1!", organization, contact);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var scope = fixture.Factory.Services.CreateScope();
        var database = scope.ServiceProvider.GetRequiredService<HelpingHands.Api.Data.HelpingHandsDbContext>();
        Assert.False(await database.Users.AnyAsync(user => user.Email == email));
        Assert.False(await database.Users.AnyAsync(user => user.DisplayName == name));
        Assert.False(await database.Recipients.AnyAsync(item => item.DisplayName == organization));
        Assert.False(await database.Charities.AnyAsync(item => database.Recipients.Any(recipient => recipient.Id == item.RecipientId && recipient.DisplayName == organization)));
    }
}
