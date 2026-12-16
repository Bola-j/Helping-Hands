namespace HelpingHands.Api.Email;

public enum WelcomeAccountType
{
    Beneficiary,
    CharityRepresentative,
    ThirdPartyRequester
}

public sealed class WelcomeEmailService(ISmtpEmailSender sender, ILogger<WelcomeEmailService> logger)
{
    public async Task SendAsync(Guid accountId, string email, WelcomeAccountType accountType)
    {
        var guide = accountType switch
        {
            WelcomeAccountType.Beneficiary => "Your beneficiary account is ready. Sign in to submit your assistance needs and track your request progress.",
            WelcomeAccountType.CharityRepresentative => "Your charity application is pending review. Sign in and upload a supporting document for coordinator review. Approval is required before your charity can receive referrals.",
            WelcomeAccountType.ThirdPartyRequester => "Your third-party requester account is ready. Sign in to submit an intake on behalf of a beneficiary and track its progress. Follow coordinator guidance if supporting information is needed.",
            _ => throw new ArgumentOutOfRangeException(nameof(accountType))
        };
        // Registration has already committed. A disconnected client must not cancel submission.
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        try
        {
            var result = await sender.SendAsync(new EmailMessage(email, "Welcome to Helping Hands",
                $"Welcome to Helping Hands! Your account has been created successfully.\n\nNext steps\n{guide}\n\nThe Helping Hands team"), timeout.Token);

            if (result.AcceptedByRelay)
                logger.LogInformation("Welcome email accepted by SMTP relay for account {AccountId}.", accountId);
            else
                logger.LogWarning("Welcome email submission for account {AccountId} ended with {Outcome}.", accountId, result.Outcome);
        }
        catch (Exception)
        {
            // Never let a mail failure change the result of a committed registration.
            logger.LogWarning("Welcome email submission failed for account {AccountId}.", accountId);
        }
    }
}
