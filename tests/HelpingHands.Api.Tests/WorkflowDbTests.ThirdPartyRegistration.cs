using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task RequesterRegistration_CreatesDistinctAccountWithoutBeneficiaryOrSession()
    {
        using var client = fixture.Client();
        var email = $"requester-{Guid.NewGuid():N}@example.test";
        var password = fixture.Password;
        using var created = await RegisterThirdPartyAsync(client, email, password);
        WorkflowDbFixture.AssertNoAuthenticationCookie(created);
        var account = await WorkflowDbFixture.JsonAsync(created, HttpStatusCode.Created);
        var id = account.GetProperty("accountId").GetGuid();
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        Assert.False(await db.Beneficiaries.AnyAsync(item => item.LinkedUserId == id));
        using var login = await WorkflowDbFixture.LoginRegisteredAsync(client, email, password);
        Assert.Equal(HttpStatusCode.NoContent, login.StatusCode);
        using var me = await client.GetAsync("/api/v1/auth/me");
        var profile = await WorkflowDbFixture.JsonAsync(me, HttpStatusCode.OK);
        Assert.Contains(profile.GetProperty("roles").EnumerateArray(), role => role.GetString() == "ThirdPartyRequester");
        Assert.DoesNotContain(profile.GetProperty("roles").EnumerateArray(), role => role.GetString() == "Requester");
        using var beneficiaries = await client.GetAsync("/api/v1/beneficiaries");
        var visible = await WorkflowDbFixture.JsonAsync(beneficiaries, HttpStatusCode.OK);
        Assert.Empty(visible.EnumerateArray());
    }

    [Fact]
    public async Task RequesterRegistration_RejectsDuplicateAndInvalidAccounts()
    {
        using var client = fixture.Client();
        var email = $"requester-{Guid.NewGuid():N}@example.test";
        using var created = await RegisterThirdPartyAsync(client, email, fixture.Password);
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        using var duplicate = await RegisterThirdPartyAsync(client, email.ToUpperInvariant(), fixture.Password);
        Assert.Equal(HttpStatusCode.BadRequest, duplicate.StatusCode);
        using var invalid = await RegisterThirdPartyAsync(client, "bad-email", fixture.Password);
        Assert.Equal(HttpStatusCode.BadRequest, invalid.StatusCode);
    }

    private static async Task<HttpResponseMessage> RegisterThirdPartyAsync(HttpClient client, string email, string password)
    {
        using var response = await client.GetAsync("/api/v1/auth/antiforgery");
        var token = await response.Content.ReadFromJsonAsync<JsonElement>();
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/register/requester")
        { Content = JsonContent.Create(new { DisplayName = "Fictional requester", Email = email, Password = password }) };
        request.Headers.Add("X-CSRF-TOKEN", token.GetProperty("requestToken").GetString());
        return await client.SendAsync(request);
    }
}
