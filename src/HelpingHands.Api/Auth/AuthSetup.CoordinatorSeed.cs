using System.Net.Mail;
using HelpingHands.Api.Data;
using Microsoft.AspNetCore.Identity;

namespace HelpingHands.Api.Auth;

public static partial class AuthSetup
{
    public static async Task SeedCoordinatorAsync(IServiceProvider services, bool allowWeakPassword)
    {
        using var scope = services.CreateScope();
        var config = scope.ServiceProvider.GetRequiredService<IConfiguration>();
        var email = config["CoordinatorSeed:Email"]?.Trim();
        var password = config["CoordinatorSeed:Password"];
        if (!MailAddress.TryCreate(email, out _) || string.IsNullOrWhiteSpace(password))
            throw new InvalidOperationException("Coordinator seed settings are incomplete.");
        var database = scope.ServiceProvider.GetRequiredService<HelpingHandsDbContext>();
        await using var transaction = await database.Database.BeginTransactionAsync();
        await EnsureCoordinator(scope.ServiceProvider, email!, password, allowWeakPassword);
        await transaction.CommitAsync();
    }

    private static async Task EnsureCoordinator(IServiceProvider services, string email, string password, bool allowWeakPassword)
    {
        var roles = services.GetRequiredService<RoleManager<AppRole>>();
        var users = services.GetRequiredService<UserManager<AppUser>>();
        await EnsureRoles(roles);
        var existing = await users.FindByEmailAsync(email);
        if (existing is not null)
        {
            if (!await users.IsInRoleAsync(existing, "Coordinator"))
                throw new InvalidOperationException("The email belongs to a non-coordinator account.");
            return;
        }
        var user = NewUser(email, "Helping Hands Coordinator");
        if (allowWeakPassword && password.Length < 12)
        {
            if (password.Length < 8) throw new InvalidOperationException("The demo password must have at least eight characters.");
            user.PasswordHash = users.PasswordHasher.HashPassword(user, password);
            Ensure(await users.CreateAsync(user));
        }
        else Ensure(await users.CreateAsync(user, password));
        Ensure(await users.AddToRoleAsync(user, "Coordinator"));
    }
}