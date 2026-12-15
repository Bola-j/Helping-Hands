using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using HelpingHands.Api.Data;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task ThirdPartyPriorHelpEvidence_IsPrivateAndSurvivesReconciliation()
    {
        using var scope = fixture.Factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        var (_, _, _, version) = await PublishedCatalogAsync(db);
        using var requester = await fixture.LoginAsync("ThirdPartyRequester");
        using var created = await PostIntakeAsync(requester, Guid.NewGuid().ToString(), IntakeBody(version.Id, "Fictional need"));
        var receipt = await WorkflowDbFixture.JsonAsync(created, HttpStatusCode.Created);
        var requestId = receipt.GetProperty("id").GetGuid();
        using var upload = await UploadPriorHelpAsync(requester, requestId);
        var file = await WorkflowDbFixture.JsonAsync(upload, HttpStatusCode.Created);
        var path = $"/api/v1/prior-help-attachments/{file.GetProperty("id").GetGuid()}/content";
        using var coordinator = await fixture.LoginAsync("Coordinator");
        using var outsider = await fixture.LoginAsync("Requester");
        Assert.Equal(HttpStatusCode.NotFound, (await outsider.GetAsync(path)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await coordinator.GetAsync(path)).StatusCode);
        var cleanup = scope.ServiceProvider.GetRequiredService<HelpingHands.Api.Storage.EvidenceStorageReconciliationService>();
        await cleanup.ReconcileAsync(CancellationToken.None);
        using var download = await requester.GetAsync(path);
        Assert.Equal(HttpStatusCode.OK, download.StatusCode);
        Assert.StartsWith("%PDF", await download.Content.ReadAsStringAsync());
    }

    private static async Task<HttpResponseMessage> UploadPriorHelpAsync(HttpClient client, Guid requestId)
    {
        using var tokenResponse = await client.GetAsync("/api/v1/auth/antiforgery");
        var token = await tokenResponse.Content.ReadFromJsonAsync<JsonElement>();
        using var content = new MultipartFormDataContent();
        var document = new ByteArrayContent("%PDF-1.4\nfictional\n%%EOF"u8.ToArray());
        document.Headers.ContentType = new MediaTypeHeaderValue("application/pdf");
        content.Add(document, "file", "fictional.pdf");
        using var request = new HttpRequestMessage(HttpMethod.Post, $"/api/v1/requester/intakes/{requestId}/prior-help-attachments") { Content = content };
        request.Headers.Add("X-CSRF-TOKEN", token.GetProperty("requestToken").GetString());
        return await client.SendAsync(request);
    }
}
