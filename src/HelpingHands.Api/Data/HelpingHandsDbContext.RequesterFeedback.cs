using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Data;

public sealed partial class HelpingHandsDbContext
{
    private static void ConfigureRequesterFeedback(ModelBuilder model) => model.Entity<RequesterFeedback>(builder =>
    {
        builder.ToTable("RequesterFeedback", table => table.HasCheckConstraint("CK_RequesterFeedback_Choice", "\"Choice\" IN ('Confirmed', 'Disputed')"));
        builder.HasKey(x => x.Id);
        builder.HasIndex(x => new { x.RequestId, x.ResolvedAt });
        builder.HasIndex(x => x.OutcomeId);
        builder.Property(x => x.Choice).HasMaxLength(20).IsRequired();
        builder.Property(x => x.Reason).HasMaxLength(1000);
        builder.Property(x => x.ResolutionReason).HasMaxLength(1000);
        builder.HasOne<AssistanceRequest>().WithMany().HasForeignKey(x => x.RequestId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Outcome>().WithMany().HasForeignKey(x => x.OutcomeId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<AppUser>().WithMany().HasForeignKey(x => x.ActorId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<AppUser>().WithMany().HasForeignKey(x => x.ResolvedById).OnDelete(DeleteBehavior.Restrict);
    });
}
