using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbFixture
{
    private static WebApplicationFactory<Program> CreateFactory(string connection) =>
        new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Development");
            builder.UseSetting("RateLimiting:AuthPermitLimit", "1000");
            builder.ConfigureAppConfiguration((_, config) => config.AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["ConnectionStrings:HelpingHands"] = connection,
                ["EvidenceStorage:ServiceUrl"] = Environment.GetEnvironmentVariable("P1_TEST_S3_URL") ?? "http://127.0.0.1:1",
                ["EvidenceStorage:Bucket"] = Environment.GetEnvironmentVariable("P1_TEST_S3_BUCKET") ?? "workflow-test",
                ["EvidenceStorage:AccessKey"] = Environment.GetEnvironmentVariable("P1_TEST_S3_ACCESS_KEY") ?? "fictional",
                ["EvidenceStorage:SecretKey"] = Environment.GetEnvironmentVariable("P1_TEST_S3_SECRET_KEY") ?? "fictional",
                ["RateLimiting:AuthPermitLimit"] = "1000"
            }));
        });

    public HttpClient Client() => Factory.CreateClient(new WebApplicationFactoryClientOptions
    {
        BaseAddress = new Uri("https://localhost"), AllowAutoRedirect = false
    });
}
