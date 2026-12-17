import { apiFetch } from './api';

export async function registerThirdPartyRequester(input) {
  const response = await apiFetch('/api/v1/auth/register/requester', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      displayName: input.displayName.trim(),
      email: input.email.trim(),
      password: input.password,
    }),
  });
  return response.json();
}
