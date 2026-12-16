using HelpingHands.Api.Email;
using Microsoft.Extensions.Logging.Abstractions;

namespace HelpingHands.Api.Tests;

public sealed class WelcomeEmailServiceTests
{
    [Theory]
    [InlineData(SmtpSendOutcome.AcceptedByRelay)]
    [InlineData(SmtpSendOutcome.Failed)]
    [InlineData(SmtpSendOutcome.Ambiguous)]
    public async Task SendAsync_SubmitsWelcomeMessageAndHandlesRelayOutcome(SmtpSendOutcome outcome)
    {
        var sender = new RecordingWelcomeSender(outcome);
        var service = new WelcomeEmailService(sender, NullLogger<WelcomeEmailService>.Instance);

        await service.SendAsync(Guid.NewGuid(), "fictional@example.test", WelcomeAccountType.Beneficiary);

        var message = Assert.Single(sender.Messages);
        Assert.Equal("fictional@example.test", message.ToAddress);
        Assert.Equal("Welcome to Helping Hands", message.Subject);
        Assert.Contains("account", message.PlainTextBody);
    }

    [Fact]
    public async Task SendAsync_UnexpectedSenderExceptionDoesNotEscape()
    {
        var sender = new RecordingWelcomeSender(throwOnSend: true);
        var service = new WelcomeEmailService(sender, NullLogger<WelcomeEmailService>.Instance);
        await service.SendAsync(Guid.NewGuid(), "fictional@example.test", WelcomeAccountType.Beneficiary);
        Assert.Single(sender.Messages);
    }

    [Theory]
    [InlineData(WelcomeAccountType.Beneficiary, "submit your assistance needs")]
    [InlineData(WelcomeAccountType.CharityRepresentative, "upload a supporting document")]
    [InlineData(WelcomeAccountType.ThirdPartyRequester, "submit an intake on behalf of a beneficiary")]
    public async Task SendAsync_IncludesAccountSpecificNextSteps(WelcomeAccountType type, string guidance)
    {
        var sender = new RecordingWelcomeSender();
        var service = new WelcomeEmailService(sender, NullLogger<WelcomeEmailService>.Instance);
        await service.SendAsync(Guid.NewGuid(), "fictional@example.test", type);
        Assert.Contains(guidance, Assert.Single(sender.Messages).PlainTextBody);
    }
}

internal sealed class RecordingWelcomeSender(
    SmtpSendOutcome outcome = SmtpSendOutcome.AcceptedByRelay, bool throwOnSend = false) : ISmtpEmailSender
{
    public System.Collections.Concurrent.ConcurrentQueue<EmailMessage> Messages { get; } = new();

    public Task<SmtpSendResult> SendAsync(EmailMessage message, CancellationToken cancellationToken = default)
    {
        Messages.Enqueue(message);
        if (throwOnSend) throw new InvalidOperationException("Fictional failure");
        return Task.FromResult(outcome switch
        {
            SmtpSendOutcome.AcceptedByRelay => SmtpSendResult.RelayAccepted("localhost", 1025),
            SmtpSendOutcome.Ambiguous => SmtpSendResult.Ambiguous("Test", "Fictional failure"),
            _ => SmtpSendResult.Failed("Test", "Fictional failure")
        });
    }
}
