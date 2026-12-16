using HelpingHands.Api.Data;
using HelpingHands.Api.Email;
using Microsoft.AspNetCore.Identity;

namespace HelpingHands.Api.Auth;

public static partial class AuthSetup
{
    private static async Task<IResult> RegisterThirdPartyRequester(ThirdPartyRequesterSignupRequest request,
        UserManager<AppUser> users, RoleManager<AppRole> roles, HelpingHandsDbContext database, WelcomeEmailService welcomeEmail, CancellationToken ct)
    {
        if (request.DisplayName is null || request.Email is null || request.Password is null ||
            !IsValidRegistration(request.DisplayName, request.Email, request.Password))
            return InvalidSignup("Provide a valid name, email and password.");
        if (!await roles.RoleExistsAsync("ThirdPartyRequester")) return RolesUnavailable();
        await using var transaction = await database.Database.BeginTransactionAsync(ct);
        var user = NewUser(request.Email.Trim(), request.DisplayName.Trim());
        var result = await CreateRegisteredUserAsync(users, user, request.Password);
        if (result is null) return RegistrationErrors(DuplicateEmail());
        if (!result.Succeeded) return RegistrationErrors(result);
        result = await users.AddToRoleAsync(user, "ThirdPartyRequester");
        if (!result.Succeeded) return RoleAssignmentFailed();
        await transaction.CommitAsync(ct);
        await welcomeEmail.SendAsync(user.Id, user.Email!, WelcomeAccountType.ThirdPartyRequester);
        return Results.Created("/api/v1/auth/me", new { accountId = user.Id, user.DisplayName, user.Email });
    }
}
