using HelpingHands.Api.Data;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;

namespace HelpingHands.Api.Tests;

public sealed class CoordinatorSeedFixture : IAsyncLifetime
{
    private readonly string database = $"helping_hands_coordinator_seed_{Guid.NewGuid():N}";
    private string? adminConnection;
    public WebApplicationFactory<Program> Factory { get; private set; } = null!;

    public async Task InitializeAsync()
    {
        var source = Environment.GetEnvironmentVariable("P1_WORKFLOW_POSTGRES");
        if (string.IsNullOrWhiteSpace(source)) throw new InvalidOperationException("An isolated PostgreSQL server is required.");
        var connection = new NpgsqlConnectionStringBuilder(source);
        if (!(connection.Database ?? "").StartsWith("helping_hands_workflow", StringComparison.Ordinal))
            throw new InvalidOperationException("The PostgreSQL server must use the workflow test connection.");
        connection.Database = "postgres";
        connection.Pooling = false;
        adminConnection = connection.ConnectionString;
        await ExecuteAdmin($"CREATE DATABASE \"{database}\"");
        connection.Database = database;
        Factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
            builder.ConfigureAppConfiguration((_, config) => config.AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    ["ConnectionStrings:HelpingHands"] = connection.ConnectionString,
                    ["EvidenceStorage:ServiceUrl"] = "http://127.0.0.1:1",
                    ["EvidenceStorage:Bucket"] = "seed-test",
                    ["EvidenceStorage:AccessKey"] = "fictional",
                    ["EvidenceStorage:SecretKey"] = "fictional",
                    ["Smtp:Host"] = "localhost",
                    ["Smtp:FromAddress"] = "test@example.test"
                })));
        using var scope = Factory.Services.CreateScope();
        await scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>().Database.MigrateAsync();
    }

    public async Task DisposeAsync()
    {
        if (Factory is not null) await Factory.DisposeAsync();
        if (adminConnection is not null) await ExecuteAdmin($"DROP DATABASE IF EXISTS \"{database}\"");
    }

    private async Task ExecuteAdmin(string sql)
    {
        await using var connection = new NpgsqlConnection(adminConnection);
        await connection.OpenAsync();
        await using var command = new NpgsqlCommand(sql, connection);
        await command.ExecuteNonQueryAsync();
    }
}