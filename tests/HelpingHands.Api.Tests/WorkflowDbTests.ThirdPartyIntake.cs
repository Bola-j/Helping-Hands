using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.AspNetCore.Identity;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task ThirdPartyIntake_RetriesWithoutDuplicatingAndProtectsReceipt()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var (_, _, _, version) = await PublishedCatalogAsync(db);
        using var client = await fixture.LoginAsync("ThirdPartyRequester");
        var key = Guid.NewGuid().ToString();
        var body = IntakeBody(version.Id, "Fictional need");
        using var first = await PostIntakeAsync(client, key, body);
        var receipt = await WorkflowDbFixture.JsonAsync(first, HttpStatusCode.Created);
        var id = receipt.GetProperty("id").GetGuid();
        using var retry = await PostIntakeAsync(client, key, body);
        Assert.Equal(id, (await WorkflowDbFixture.JsonAsync(retry, HttpStatusCode.Created)).GetProperty("id").GetGuid());
        using var conflict = await PostIntakeAsync(client, key, IntakeBody(version.Id, "Changed"));
        Assert.Equal(HttpStatusCode.Conflict, conflict.StatusCode);
        Assert.Equal(1, await db.ThirdPartyIntakes.CountAsync(x => x.RequestId == id));
        var saved = await db.ThirdPartyIntakes.SingleAsync(x => x.RequestId == id);
        Assert.Equal("Fictional prior help", saved.PriorHelpDescription);
        Assert.Single(await db.RequestNeeds.Where(x => x.RequestId == id).ToListAsync());
        using var own = await client.GetAsync($"/api/v1/requester/intakes/{id}");
        Assert.Equal(HttpStatusCode.OK, own.StatusCode);
        using var legacy = await fixture.LoginAsync("Requester");
        Assert.Equal(HttpStatusCode.NotFound, (await legacy.GetAsync($"/api/v1/requester/intakes/{id}")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await PostIntakeAsync(legacy, Guid.NewGuid().ToString(), body)).StatusCode);
        using var other = fixture.Client();
        var email = $"other-{Guid.NewGuid():N}@example.test";
        using var registered = await RegisterThirdPartyAsync(other, email, fixture.Password);
        Assert.Equal(HttpStatusCode.Created, registered.StatusCode);
        using var login = await WorkflowDbFixture.LoginRegisteredAsync(other, email, fixture.Password);
        Assert.Equal(HttpStatusCode.NoContent, login.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await other.GetAsync($"/api/v1/requester/intakes/{id}")).StatusCode);
    }

    [Fact]
    public async Task ThirdPartyIntake_RejectsInvalidNeedsWithoutPersistingCase()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        using var client = await fixture.LoginAsync("ThirdPartyRequester");
        var key = Guid.NewGuid().ToString();
        var actor = fixture.UserIds["ThirdPartyRequester"];
        var casesBefore = await db.Beneficiaries.CountAsync(x => x.CreatedByUserId == actor);
        var requestsBefore = await db.Requests.CountAsync(x => x.SubmittedByUserId == actor);
        using var response = await PostIntakeAsync(client, key, IntakeBody(Guid.NewGuid(), "Fictional need"));
        Assert.Equal(HttpStatusCode.Conflict, response.StatusCode);
        Assert.False(await db.ThirdPartyIntakes.AnyAsync(x => x.IdempotencyKey == key));
        Assert.Equal(casesBefore, await db.Beneficiaries.CountAsync(x => x.CreatedByUserId == actor));
        Assert.Equal(requestsBefore, await db.Requests.CountAsync(x => x.SubmittedByUserId == actor));
    }

    private static object IntakeBody(Guid version, string description) => new
    {
        DisplayName = "Fictional case", ContactDetails = (string?)null, IsFamily = false,
        Description = description, AuthorityConfirmed = true, SharingAgreed = true,
        Needs = new[] { new { StandardVersionId = version, Quantity = 2m } },
        PriorHelpDescription = "Fictional prior help", PriorHelpQuantity = 1m, PriorHelpDate = "2026-01-01"
    };

    [Fact]
    public async Task ThirdPartyIntake_RevokedRoleCannotReadUsingExistingSession()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var (_, _, _, version) = await PublishedCatalogAsync(db);
        using var client = fixture.Client();
        var email = $"revoked-{Guid.NewGuid():N}@example.test";
        using var registered = await RegisterThirdPartyAsync(client, email, fixture.Password);
        Assert.Equal(HttpStatusCode.Created, registered.StatusCode);
        using var login = await WorkflowDbFixture.LoginRegisteredAsync(client, email, fixture.Password);
        Assert.Equal(HttpStatusCode.NoContent, login.StatusCode);
        using var created = await PostIntakeAsync(client, Guid.NewGuid().ToString(), IntakeBody(version.Id, "Fictional need"));
        var id = (await WorkflowDbFixture.JsonAsync(created, HttpStatusCode.Created)).GetProperty("id").GetGuid();
        var users = scope.ServiceProvider.GetRequiredService<UserManager<AppUser>>();
        var user = await users.FindByEmailAsync(email);
        Assert.True((await users.RemoveFromRoleAsync(user!, "ThirdPartyRequester")).Succeeded);
        using var after = await client.GetAsync($"/api/v1/requester/requests/{id}/progress");
        Assert.Equal(HttpStatusCode.NotFound, after.StatusCode);
    }

    [Fact]
    public async Task ThirdPartyIntake_ConcurrentRetriesCreateOnlyOneRequest()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var (_, _, _, version) = await PublishedCatalogAsync(db);
        using var first = await fixture.LoginAsync("ThirdPartyRequester");
        using var second = await fixture.LoginAsync("ThirdPartyRequester");
        var key = Guid.NewGuid().ToString();
        var body = IntakeBody(version.Id, "Fictional concurrent request");
        var responses = await Task.WhenAll(PostIntakeAsync(first, key, body), PostIntakeAsync(second, key, body));
        using var left = responses[0];
        using var right = responses[1];
        var leftReceipt = await WorkflowDbFixture.JsonAsync(left, HttpStatusCode.Created);
        var rightReceipt = await WorkflowDbFixture.JsonAsync(right, HttpStatusCode.Created);
        Assert.Equal(leftReceipt.GetProperty("id").GetGuid(), rightReceipt.GetProperty("id").GetGuid());
        Assert.Equal(1, await db.ThirdPartyIntakes.CountAsync(x => x.IdempotencyKey == key));
    }

    private static async Task<HttpResponseMessage> PostIntakeAsync(HttpClient client, string key, object body)
    {
        using var tokenResponse = await client.GetAsync("/api/v1/auth/antiforgery");
        var token = await tokenResponse.Content.ReadFromJsonAsync<JsonElement>();
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/requester/intakes") { Content = JsonContent.Create(body) };
        request.Headers.Add("X-CSRF-TOKEN", token.GetProperty("requestToken").GetString());
        request.Headers.Add("Idempotency-Key", key);
        return await client.SendAsync(request);
    }
}
