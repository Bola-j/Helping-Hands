using HelpingHands.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql;

namespace HelpingHands.Api.Tests;

public sealed partial class WorkflowDbTests
{
    [Fact]
    public async Task ThirdPartyMigration_UpgradesExistingIntakeAndPreservesOriginalCase()
    {
        var connection = Environment.GetEnvironmentVariable("P1_WORKFLOW_POSTGRES")!;
        var name = "helping_hands_workflow_requester_" + Guid.NewGuid().ToString("N");
        await using var admin = new NpgsqlConnection(connection);
        await admin.OpenAsync();
        await new NpgsqlCommand($"CREATE DATABASE \"{name}\"", admin).ExecuteNonQueryAsync();
        var builder = new NpgsqlConnectionStringBuilder(connection) { Database = name, Pooling = false };
        try { await VerifyThirdPartyUpgradeAsync(builder.ConnectionString); }
        finally { await new NpgsqlCommand($"DROP DATABASE \"{name}\"", admin).ExecuteNonQueryAsync(); }
    }

    private static async Task VerifyThirdPartyUpgradeAsync(string connection)
    {
        await using var db = new HelpingHandsDbContext(new DbContextOptionsBuilder<HelpingHandsDbContext>().UseNpgsql(connection).Options);
        var migrator = db.GetService<IMigrator>();
        await migrator.MigrateAsync("20261215023519_ThirdPartyIntake");
        var user = new AppUser { UserName = "fictional", NormalizedUserName = "FICTIONAL", DisplayName = "Fictional" };
        var beneficiary = new Beneficiary { CreatedByUserId = user.Id, Reference = "BEN-00000001", DisplayName = "Fictional" };
        var request = new AssistanceRequest { BeneficiaryId = beneficiary.Id, SubmittedByUserId = user.Id, Reference = "REQ-00000001", Description = "Fictional", AuthorityConfirmed = true, SharingAgreed = true };
        db.AddRange(user, beneficiary, request);
        await db.SaveChangesAsync();
        var intakeId = Guid.NewGuid();
        await db.Database.ExecuteSqlInterpolatedAsync($"INSERT INTO \"ThirdPartyIntake\" (\"Id\", \"RequestId\", \"SubmitterId\", \"IdempotencyKey\", \"PayloadHash\") VALUES ({intakeId}, {request.Id}, {user.Id}, {'k'.ToString()}, {'h'.ToString()})");
        await migrator.MigrateAsync();
        var retained = await db.ThirdPartyIntakes.AsNoTracking().SingleAsync(x => x.Id == intakeId);
        Assert.Equal(beneficiary.Id, retained.OriginalBeneficiaryId);
        Assert.True(await db.Roles.AnyAsync(x => x.NormalizedName == "THIRDPARTYREQUESTER"));
    }
}
