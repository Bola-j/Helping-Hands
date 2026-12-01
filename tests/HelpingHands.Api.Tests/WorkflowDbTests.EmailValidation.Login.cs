using System.Net;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task Login_RejectsBlankAndMalformedEmailsWithoutIssuingCookie()
    {
        using var client = fixture.Client();
        foreach (var email in new[] { "", "   ", "not-an-email", "person@invalid" })
        {
            using var response = await WorkflowDbFixture.PostAsync(client, "/api/v1/auth/login", new { Email = email, Password = fixture.Password });
            Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
            Assert.False(response.Headers.Contains("Set-Cookie"));
        }
    }
}
