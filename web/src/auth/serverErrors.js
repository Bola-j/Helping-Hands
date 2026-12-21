// Reads ASP.NET validation and Identity errors and returns { field: "message" }.
export async function readServerFieldErrors(error) {
  const fields = {};
  try {
    const body = await error.response.clone().json();
    const errors = body && body.errors;
    if (errors && typeof errors === 'object' && !Array.isArray(errors)) {
      for (const [key, value] of Object.entries(errors)) {
        const message = Array.isArray(value) ? value[0] : value;
        if (typeof message === 'string') fields[fieldForError(key)] ??= messageForError(key, message);
      }
    }
    const identityErrors = body && body.Errors;
    if (Array.isArray(identityErrors)) {
      for (const item of identityErrors) {
        if (typeof item?.Description !== 'string') continue;
        const field = fieldForError(item.Code);
        fields[field] ??= messageForError(item.Code, item.Description);
      }
    }
  } catch {
    // No readable body: the form-level message is enough.
  }
  return fields;
}

function messageForError(code, fallback) {
  const messages = {
    PasswordTooShort: 'Use at least 12 characters.',
    PasswordRequiresLower: 'Include a lowercase letter.',
    PasswordRequiresUpper: 'Include an uppercase letter.',
    PasswordRequiresDigit: 'Include a number.',
    PasswordRequiresNonAlphanumeric: 'Include a special character.',
  };
  return messages[code] ?? fallback;
}

function fieldForError(code = '') {
  const normalized = code.toLowerCase();
  if (normalized.includes('password')) return 'password';
  if (normalized.includes('email')) return 'email';
  return normalized === 'registration' ? 'registration' : code.charAt(0).toLowerCase() + code.slice(1);
}
