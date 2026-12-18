import { NeedClarification } from './NeedClarification.jsx';

import { formatLocalizedNumber, tr, trAttribute, trTemplate } from '../i18n/translate.js';
function formatQuantity(value) {
  return formatLocalizedNumber(value, { maximumFractionDigits: 2 });
}

function NeedProgressCard({ need, index, request, requestId, onSubmitted }) {
  const required = Number(need.requiredQuantity ?? 0);
  const assigned = Number(need.assignedQuantity ?? 0);
  const accepted = Number(need.acceptedQuantity ?? 0);
  const ratio = required > 0 ? Math.min(100, Math.round((accepted / required) * 100)) : 0;
  const portions = need.assignments ?? [];
  return <article className="request-progress-need"><h3>{tr("Need")} {index + 1}: {need.service ?? need.standard ?? tr('Requested support')}</h3><p className="request-progress-standard">{need.standard ?? tr('Service standard')}</p><div className="request-progress-metrics"><Metric label={trAttribute("label", "Requested")} value={formatQuantity(required)} /><Metric label={trAttribute("label", "Assigned")} value={formatQuantity(assigned)} /><Metric label={trAttribute("label", "Accepted")} value={formatQuantity(accepted)} /><Metric label={trAttribute("label", "Still to fulfill")} value={formatQuantity(need.remainingQuantity ?? Math.max(0, required - accepted))} /></div><div className="request-progress-bar" role="progressbar" aria-label={trTemplate('Need {count} accepted progress', { count: index + 1 })} aria-valuemin="0" aria-valuemax="100" aria-valuenow={ratio}><span style={{ width: `${ratio}%` }} /></div><p className="request-progress-bar-label">{ratio}{tr("% accepted")}</p>{portions.length > 0 ? <div><h4>{tr("Assigned portions")}</h4><ul className="request-progress-portions">{portions.map((portion, portionIndex) => <li key={portion.id ?? portionIndex}><strong>{portion.scopeDescription || portion.reference || trTemplate('Portion {count}', { count: portionIndex + 1 })}</strong><span>{formatQuantity(portion.acceptedQuantity)} {tr("accepted of")} {formatQuantity(portion.assignedQuantity)} {tr("assigned")}</span><small>{tr(portion.status)} · {portion.reference}</small>{portion.outcomes?.map(outcome => <small key={outcome.id}>{tr("Outcome")} {outcome.reference}: {formatQuantity(outcome.reportedQuantity)} {tr("reported ·")} {tr(outcome.status)}</small>)}</li>)}</ul></div> : <p className="request-progress-muted">{tr("No portions have been assigned yet.")}</p>}{need.status === 'Clarification' && need.needId && <NeedClarification request={request} requestId={requestId} needId={need.needId} onSubmitted={onSubmitted} />}</article>;
}

function Metric({ label, value }) {
  return <div><span>{label}</span><strong>{value}</strong></div>;
}

export function RequestProgressDetails({ progress, request, onSubmitted }) {
  if (!progress) return <p className="request-progress-card">{tr("Choose a request to see its progress.")}</p>;
  return <article className="request-progress-card"><div className="request-progress-detail-heading"><div><p className="request-progress-eyebrow">{tr("Request reference")}</p><h2>{progress.reference}</h2></div><span className="request-progress-status">{tr(progress.status)}</span></div>{progress.description && <p className="request-progress-description">{progress.description}</p>}<p className="request-progress-privacy">{tr("Private evidence and uploaded documents are not displayed.")}</p><section aria-label={trAttribute("aria-label", "Need progress")} className="request-progress-needs">{(progress.needs ?? []).map((need, index) => <NeedProgressCard key={need.needId ?? index} need={need} index={index} request={request} requestId={progress.id} onSubmitted={onSubmitted} />)}</section>{!progress.needs?.length && <p className="request-progress-muted">{tr("No individual needs are listed for this request.")}</p>}</article>;
}
