import { useEffect, useState } from 'react';
import { ApiError } from '../session/ApiError.js';

import { tr, trAttribute } from '../i18n/translate.js';
export function NeedClarification({ request, requestId, needId, onSubmitted }) {
  const [reason, setReason] = useState('');
  const [explanation, setExplanation] = useState('');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    let active = true;
    request(`/api/v1/requests/${requestId}/needs/${needId}/history`)
      .then(response => response.json())
      .then(history => { if (active) setReason([...history].reverse().find(item => item.action === 'Clarification')?.reason ?? ''); })
      .catch(() => { if (active) setError('The clarification note could not be loaded. Refresh and try again.'); });
    return () => { active = false; };
  }, [request, requestId, needId]);

  async function submit(event) {
    event.preventDefault();
    if (!explanation.trim() || busy) return;
    setBusy(true); setError('');
    try {
      const detail = await (await request(`/api/v1/requests/${requestId}`)).json();
      await request(`/api/v1/requests/${requestId}/needs/${needId}/clarifications`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ explanation: explanation.trim(), version: detail.version }),
      });
      onSubmitted(requestId);
    } catch (failure) {
      setError(failure instanceof ApiError && failure.status === 409
        ? tr("This request changed. Refresh to see its latest status before trying again.")
        : tr("Your response could not be sent. Check your connection and try again."));
    } finally { setBusy(false); }
  }

  return <form className="request-clarification" onSubmit={submit}>
    <h4>{tr("Clarification requested")}</h4>
    {reason && <p>{tr("Coordinator note:")} {reason}</p>}
    {error && <p role="alert" className="request-progress-error">{tr(error)}</p>}
    <label> {tr("Your response")}<textarea value={explanation} maxLength={2000} required onChange={event => setExplanation(event.target.value)} /></label>
    <button type="submit" className="request-progress-action" disabled={busy || !explanation.trim()}>{busy ? tr("Sending…") : tr("Send clarification")}</button>
  </form>;
}
