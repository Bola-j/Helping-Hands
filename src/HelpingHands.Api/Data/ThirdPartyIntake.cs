namespace HelpingHands.Api.Data;

public sealed class ThirdPartyIntake
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid RequestId { get; set; }
    public Guid SubmitterId { get; set; }
    public Guid OriginalBeneficiaryId { get; set; }
    public string IdempotencyKey { get; set; } = "";
    public string PayloadHash { get; set; } = "";
    public string? PriorHelpDescription { get; set; }
    public decimal? PriorHelpQuantity { get; set; }
    public DateOnly? PriorHelpDate { get; set; }
}
