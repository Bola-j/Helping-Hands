using System.Security.Claims;
using HelpingHands.Api.Data;
using HelpingHands.Api.Storage;
using Microsoft.EntityFrameworkCore;

namespace HelpingHands.Api.Features;

public static partial class DemoEndpoints
{
    private static async Task<IResult> UploadPriorHelp(Guid id, HttpRequest request, ClaimsPrincipal user, HelpingHandsDbContext db, IEvidenceStorage storage, CancellationToken ct)
    {
        if (!await CurrentThirdPartyRequester(user, db, ct) || !await db.ThirdPartyIntakes.AnyAsync(x => x.RequestId == id && x.SubmitterId == Actor(user) && x.PriorHelpDescription != null, ct)) return Results.NotFound();
        var file = await ReadValidAttachmentAsync(request, ct);
        if (file is null) return Bad("Provide one PDF, JPEG or PNG of up to 10 MiB.");
        return await StoreAttachmentAsync(file, storage, (key, token) => SavePriorHelp(id, file, key, user, db, token), ct);
    }

    private static async Task<IResult> SavePriorHelp(Guid id, IFormFile file, string key, ClaimsPrincipal user, HelpingHandsDbContext db, CancellationToken ct)
    {
        var attachment = new PriorHelpAttachment { RequestId = id, UploadedByUserId = Actor(user), StorageKey = key, OriginalName = Path.GetFileName(file.FileName), MediaType = file.ContentType, SizeBytes = file.Length };
        db.PriorHelpAttachments.Add(attachment);
        await db.SaveChangesAsync(ct);
        return Results.Created($"/api/v1/prior-help-attachments/{attachment.Id}/content", new { attachment.Id, attachment.OriginalName, attachment.MediaType, attachment.SizeBytes });
    }

    private static async Task<IResult> DownloadPriorHelp(Guid id, HttpContext context, ClaimsPrincipal user, HelpingHandsDbContext db, IEvidenceStorage storage, CancellationToken ct)
    {
        var attachment = await db.PriorHelpAttachments.AsNoTracking().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (attachment is null || !Coordinator(user) && !(await CurrentThirdPartyRequester(user, db, ct) && await db.ThirdPartyIntakes.AnyAsync(x => x.RequestId == attachment.RequestId && x.SubmitterId == Actor(user), ct))) return Results.NotFound();
        var response = await storage.OpenReadAsync(attachment.StorageKey, ct);
        context.Response.RegisterForDispose(response);
        context.Response.Headers.CacheControl = "no-store";
        return Results.Stream(response.ResponseStream, attachment.MediaType, attachment.OriginalName);
    }
}
