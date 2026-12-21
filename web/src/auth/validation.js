// Client-side checks. The server stays the source of truth: if it rejects
// something these checks allowed, the form shows the server's message instead.
// Must match options.Password.RequiredLength in the API (AuthSetup.Options.cs).
export const PASSWORD_MIN = 12;
export const PASSWORD_HINT = 'Use at least 12 characters, including uppercase and lowercase letters, a number, and a special character.';

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export const required = (value, message) => (value.trim() ? '' : message);

export function validEmail(value) {
  if (!value.trim()) return 'Enter your email address.';
  return EMAIL.test(value.trim()) ? '' : 'Enter an email address like name@example.org.';
}

export function validPassword(value) {
  if (!value) return 'Create a password.';
  if (value.length < PASSWORD_MIN) return `Use at least ${PASSWORD_MIN} characters.`;
  if (!/[a-z]/.test(value)) return 'Include a lowercase letter.';
  if (!/[A-Z]/.test(value)) return 'Include an uppercase letter.';
  if (!/[0-9]/.test(value)) return 'Include a number.';
  if (!/[^a-zA-Z0-9]/.test(value)) return 'Include a special character.';
  return '';
}

export function validPasswordConfirmation(password, confirmation) {
  if (!confirmation) return 'Confirm your password.';
  return confirmation === password ? '' : 'Passwords do not match.';
}
