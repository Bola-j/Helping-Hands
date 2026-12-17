import { ApiError } from '../session/ApiError';

export async function loadRequesterCatalog(request) {
  const items = [];
  let cursor = '';
  do {
    const query = new URLSearchParams({ limit: '100' });
    if (cursor) query.set('cursor', cursor);
    const response = await request(`/api/v1/catalog/current?${query}`);
    const page = await response.json();
    if (!Array.isArray(page.items)) throw new ApiError('unexpected', null);
    items.push(...page.items);
    cursor = page.nextCursor ?? '';
  } while (cursor);
  return items;
}

export async function createRequesterIntake(request, payload, idempotencyKey) {
  const response = await request('/api/v1/requester/intakes', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Idempotency-Key': idempotencyKey },
    body: JSON.stringify(payload),
  });
  const receipt = await response.json();
  if (typeof receipt.id !== 'string' || typeof receipt.reference !== 'string') {
    throw new ApiError('unexpected', null);
  }
  return receipt;
}

export async function uploadPriorHelpEvidence(request, requestId, file) {
  const body = new FormData();
  body.set('file', file);
  const response = await request(`/api/v1/requester/intakes/${requestId}/prior-help-attachments`, {
    method: 'POST', body,
  });
  return response.json();
}

export async function loadRequesterRequests(request) {
  const items = [];
  let cursor = '';
  do {
    const query = new URLSearchParams({ limit: '100' });
    if (cursor) query.set('cursor', cursor);
    const response = await request(`/api/v1/requester/requests?${query}`);
    const page = await response.json();
    if (!Array.isArray(page)) throw new ApiError('unexpected', null);
    items.push(...page);
    cursor = response.headers.get('X-Next-Cursor') ?? '';
  } while (cursor);
  return items;
}

export async function loadRequesterProgress(request, requestId) {
  const response = await request(`/api/v1/requester/requests/${requestId}/progress`);
  return response.json();
}

export async function sendRequesterFeedback(request, requestId, outcomeId, payload) {
  const response = await request(`/api/v1/requester/intakes/${requestId}/outcomes/${outcomeId}/feedback`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload),
  });
  return response.json();
}

export async function downloadRequesterEvidence(request, attachmentId) {
  const response = await request(`/api/v1/attachments/${attachmentId}/content`);
  return response.blob();
}

export async function downloadPriorHelpEvidence(request, attachmentId) {
  const response = await request(`/api/v1/prior-help-attachments/${attachmentId}/content`);
  return response.blob();
}
