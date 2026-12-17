using HelpingHands.Api.Auth;
using HelpingHands.Api.Data;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace HelpingHands.Api.Tests;

[Trait("Category", "PostgresIntegration")]
public sealed class CoordinatorSeedTests(CoordinatorSeedFixture fixture) : IClassFixture<CoordinatorSeedFixture>
{
    [Fact]
    public async Task ExplicitDemoExceptionCreatesCoordinatorWithoutResettingExistingPassword()
    {
        var email = $"seed-{Guid.NewGuid():N}@example.test";
        const string password = "demo1234";
        await using var factory = Configure(email, password);
        await AuthSetup.SeedCoordinatorAsync(factory.Services, true);
        await using var retry = Configure(email, "different123");
        await AuthSetup.SeedCoordinatorAsync(retry.Services, false);
        using var scope = factory.Services.CreateScope();
        var users = scope.ServiceProvider.GetRequiredService<UserManager<AppUser>>();
        var user = await users.FindByEmailAsync(email);
        Assert.NotNull(user);
        Assert.True(await users.IsInRoleAsync(user, "Coordinator"));
        Assert.True(await users.CheckPasswordAsync(user, password));
    }

    [Fact]
    public async Task WeakPasswordIsRejectedWithoutExplicitException()
    {
        var email = $"seed-{Guid.NewGuid():N}@example.test";
        await using var factory = Configure(email, "demo1234");
        await Assert.ThrowsAsync<InvalidOperationException>(() => AuthSetup.SeedCoordinatorAsync(factory.Services, false));
        using var scope = factory.Services.CreateScope();
        var users = scope.ServiceProvider.GetRequiredService<UserManager<AppUser>>();
        Assert.Null(await users.FindByEmailAsync(email));
    }

    private WebApplicationFactory<Program> Configure(string email, string password) =>
        fixture.Factory.WithWebHostBuilder(builder => builder.ConfigureAppConfiguration((_, config) =>
            config.AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["CoordinatorSeed:Email"] = email,
                ["CoordinatorSeed:Password"] = password
            })));
}