using HelpingHands.Api.Features.Needs;

namespace HelpingHands.Api.Features;

public sealed record ThirdPartyIntakeInput(string? DisplayName, string? ContactDetails, bool IsFamily,
    string? Description, bool AuthorityConfirmed, bool SharingAgreed, IReadOnlyList<NeedSelection?>? Needs,
    string? PriorHelpDescription, decimal? PriorHelpQuantity, DateOnly? PriorHelpDate);
