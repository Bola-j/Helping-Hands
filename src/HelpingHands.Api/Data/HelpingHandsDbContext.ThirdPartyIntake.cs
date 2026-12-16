using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Data;

public sealed partial class HelpingHandsDbContext
{
    private static void ConfigureThirdPartyIntake(ModelBuilder model) => model.Entity<ThirdPartyIntake>(builder =>
    {
        builder.ToTable("ThirdPartyIntake", table => table.HasCheckConstraint("CK_ThirdPartyIntake_PriorQuantity", "\"PriorHelpQuantity\" IS NULL OR \"PriorHelpQuantity\" > 0"));
        builder.HasKey(x => x.Id);
        builder.HasIndex(x => new { x.SubmitterId, x.IdempotencyKey }).IsUnique();
        builder.HasIndex(x => x.RequestId).IsUnique();
        builder.Property(x => x.IdempotencyKey).HasMaxLength(128).IsRequired();
        builder.Property(x => x.PayloadHash).HasMaxLength(64).IsRequired();
        builder.Property(x => x.PriorHelpDescription).HasMaxLength(4000);
        builder.Property(x => x.PriorHelpQuantity).HasPrecision(18, 3);
        builder.HasOne<AssistanceRequest>().WithMany().HasForeignKey(x => x.RequestId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<AppUser>().WithMany().HasForeignKey(x => x.SubmitterId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Beneficiary>().WithMany().HasForeignKey(x => x.OriginalBeneficiaryId).OnDelete(DeleteBehavior.Restrict);
    });
}
