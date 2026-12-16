namespace HelpingHands.Api.Auth;

public sealed record ThirdPartyRequesterSignupRequest(string? DisplayName, string? Email, string? Password);
