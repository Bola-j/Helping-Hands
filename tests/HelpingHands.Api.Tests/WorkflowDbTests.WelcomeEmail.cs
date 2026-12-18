using System.Net;
using HelpingHands.Api.Email;
using HelpingHands.Api.Configuration;
using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Theory]
    [InlineData(WelcomeAccountType.Beneficiary)]
    [InlineData(WelcomeAccountType.CharityRepresentative)]
    [InlineData(WelcomeAccountType.ThirdPartyRequester)]
    public async Task Registration_WelcomeEmailReachesLocalSmtpCatcher(WelcomeAccountType type)
    {
        await using var catcher = new SmtpEmailSenderTests.FakeSmtpCatcher(SmtpEmailSenderTests.FakeSmtpBehavior.AcceptMessage);
        using var factory = fixture.Factory.WithWebHostBuilder(builder => builder.ConfigureTestServices(services =>
            services.PostConfigure<SmtpOptions>(options =>
            {
                options.Host = "127.0.0.1";
                options.Port = catcher.Port;
                options.FromAddress = "welcome@example.test";
                options.Username = null;
                options.Password = null;
                options.UseSsl = false;
            })));
        using var client = factory.CreateClient(new() { BaseAddress = new Uri("https://localhost") });
        var email = $"welcome-{Guid.NewGuid():N}@example.test";
        var password = $"{Guid.NewGuid():N}Aa1!";
        using var response = await RegisterWelcomeAccountAsync(client, type, email, password);

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        Assert.Contains($"RCPT TO:<{email}>", catcher.Transcript);
        Assert.Contains("Subject: Welcome to Helping Hands", catcher.Transcript);
        Assert.Contains("Next steps", catcher.Transcript);
    }

    [Fact]
    public async Task Registration_RollbackDoesNotSendWelcomeEmail()
    {
        var sender = new RecordingWelcomeSender();
        using var factory = fixture.Factory.WithWebHostBuilder(builder => builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<ISmtpEmailSender>();
            services.AddSingleton<ISmtpEmailSender>(sender);
        }));
        using var scope = fixture.Factory.Services.CreateScope();
        var database = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        await RegistrationFailureFixture.InstallAsync(database, "Beneficiary");
        try
        {
            using var client = factory.CreateClient(new() { BaseAddress = new Uri("https://localhost") });
            var email = $"rollback-{Guid.NewGuid():N}@example.test";
            using var response = await WorkflowDbFixture.RegisterBeneficiaryAsync(client, "Fictional beneficiary", email, $"{Guid.NewGuid():N}Aa1!");
            Assert.Equal(HttpStatusCode.InternalServerError, response.StatusCode);
            Assert.False(await database.Users.AnyAsync(user => user.Email == email));
            Assert.DoesNotContain(sender.Messages, message =>
                message.Subject == "Welcome to Helping Hands" && message.ToAddress == email);
        }
        finally { await RegistrationFailureFixture.RemoveAsync(database, "Beneficiary"); }
    }

    [Theory]
    [InlineData(WelcomeAccountType.Beneficiary, SmtpSendOutcome.AcceptedByRelay)]
    [InlineData(WelcomeAccountType.CharityRepresentative, SmtpSendOutcome.AcceptedByRelay)]
    [InlineData(WelcomeAccountType.ThirdPartyRequester, SmtpSendOutcome.AcceptedByRelay)]
    [InlineData(WelcomeAccountType.Beneficiary, SmtpSendOutcome.Failed)]
    [InlineData(WelcomeAccountType.CharityRepresentative, SmtpSendOutcome.Failed)]
    [InlineData(WelcomeAccountType.ThirdPartyRequester, SmtpSendOutcome.Failed)]
    public async Task Registration_SendsWelcomeOnceAfterSuccess_EvenWhenRelayFails(WelcomeAccountType type, SmtpSendOutcome outcome)
    {
        var sender = new RecordingWelcomeSender(outcome);
        using var factory = fixture.Factory.WithWebHostBuilder(builder => builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<ISmtpEmailSender>();
            services.AddSingleton<ISmtpEmailSender>(sender);
        }));
        using var client = factory.CreateClient(new() { BaseAddress = new Uri("https://localhost") });
        var email = $"welcome-{Guid.NewGuid():N}@example.test";
        var password = $"{Guid.NewGuid():N}Aa1!";

        Task<HttpResponseMessage> Register() => RegisterWelcomeAccountAsync(client, type, email, password);

        using var created = await Register();
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var welcomeMessages = sender.Messages.Where(message =>
            message.Subject == "Welcome to Helping Hands" && message.ToAddress == email);
        var message = Assert.Single(welcomeMessages);
        Assert.Equal(email, message.ToAddress);
        using var duplicate = await Register();
        Assert.False(duplicate.IsSuccessStatusCode);
        using var invalid = await WorkflowDbFixture.RegisterBeneficiaryAsync(client, "", "invalid", password);
        Assert.False(invalid.IsSuccessStatusCode);
        Assert.Single(sender.Messages.Where(message =>
            message.Subject == "Welcome to Helping Hands" && message.ToAddress == email));
    }

    private static Task<HttpResponseMessage> RegisterWelcomeAccountAsync(HttpClient client, WelcomeAccountType type, string email, string password) => type switch
    {
        WelcomeAccountType.Beneficiary => WorkflowDbFixture.RegisterBeneficiaryAsync(client, "Fictional beneficiary", email, password),
        WelcomeAccountType.CharityRepresentative => WorkflowDbFixture.RegisterCharityAsync(client, "Fictional representative", email, password, "Fictional charity", "contact@example.test"),
        WelcomeAccountType.ThirdPartyRequester => RegisterThirdPartyAsync(client, email, password),
        _ => throw new ArgumentOutOfRangeException(nameof(type))
    };
}
