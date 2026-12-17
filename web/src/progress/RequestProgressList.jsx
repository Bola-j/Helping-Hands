
import { tr, trAttribute } from '../i18n/translate.js';export function RequestProgressList({ requests, selectedId, onSelect }) {
  if (!requests.length) return <div className="request-progress-empty"><h3>{tr("No requests yet")}</h3><p>{tr("When you submit a request, you can follow its progress here.")}</p><a className="request-progress-action" href="/requests/new">{tr("Make a request")}</a></div>;
  return <ul className="request-progress-list">{requests.map(item => <li key={item.id}><button type="button" className={selectedId === item.id ? 'is-selected' : ''} aria-current={selectedId === item.id ? 'true' : undefined} onClick={() => onSelect(item.id)}><strong>{item.reference}</strong><span>{tr(item.status)}</span><small>{item.needs?.length ?? 0} {tr(item.needs?.length === 1 ? 'need' : 'needs')}</small></button></li>)}</ul>;
}
