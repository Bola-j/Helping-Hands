using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Data;

public sealed partial class HelpingHandsDbContext
{
    private static void ConfigurePriorHelpAttachment(ModelBuilder model) => model.Entity<PriorHelpAttachment>(builder =>
    {
        builder.ToTable("PriorHelpAttachment", table => table.HasCheckConstraint("CK_PriorHelpAttachment_Size", "\"SizeBytes\" > 0"));
        builder.HasKey(x => x.Id);
        builder.HasIndex(x => x.StorageKey).IsUnique();
        builder.HasIndex(x => x.RequestId);
        builder.Property(x => x.StorageKey).HasMaxLength(500).IsRequired();
        builder.Property(x => x.OriginalName).HasMaxLength(255).IsRequired();
        builder.Property(x => x.MediaType).HasMaxLength(150).IsRequired();
        builder.HasOne<AssistanceRequest>().WithMany().HasForeignKey(x => x.RequestId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<AppUser>().WithMany().HasForeignKey(x => x.UploadedByUserId).OnDelete(DeleteBehavior.Restrict);
    });
}
