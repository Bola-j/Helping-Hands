using System.Text.RegularExpressions;

namespace HelpingHands.Api.Auth;

public static partial class AuthSetup
{
    private static bool IsValidEmail(string? email)
    {
        if (string.IsNullOrWhiteSpace(email)) return false;
        var trimmed = email.Trim();
        return trimmed.Length <= 320 && Regex.IsMatch(trimmed, @"^[^\s@]+@[^\s@]+\.[^\s@]+$");
    }
}
