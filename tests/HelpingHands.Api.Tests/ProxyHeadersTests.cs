using System.Net;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.AspNetCore.TestHost;

namespace HelpingHands.Api.Tests;

public sealed class ProxyHeadersTests
{
    [Theory]
    [InlineData("172.30.49.2", 200)]
    [InlineData("172.30.49.3", 500)]
    public async Task AntiforgeryAcceptsHttpsOnlyFromTrustedProxy(string peer, int status)
    {
        await using var factory = CreateFactory();
        var context = await factory.Server.SendAsync(request =>
        {
            request.Connection.RemoteIpAddress = IPAddress.Parse(peer);
            request.Request.Scheme = "http";
            request.Request.Path = "/api/v1/auth/antiforgery";
            request.Request.Headers["X-Forwarded-Proto"] = "https";
            request.Request.Headers["X-Forwarded-For"] = "203.0.113.1";
        });
        Assert.Equal(status, context.Response.StatusCode);
    }

    private static WebApplicationFactory<Program> CreateFactory() =>
        new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
            builder.ConfigureAppConfiguration((_, config) => config.AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    ["ReverseProxy:Address"] = "172.30.49.2",
                    ["EvidenceStorage:ServiceUrl"] = "http://127.0.0.1:1",
                    ["EvidenceStorage:Bucket"] = "test-bucket",
                    ["EvidenceStorage:AccessKey"] = "fictional",
                    ["EvidenceStorage:SecretKey"] = "fictional",
                    ["Smtp:Host"] = "localhost",
                    ["Smtp:FromAddress"] = "test@example.test"
                })));
}
