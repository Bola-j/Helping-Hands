import { tr } from '../i18n/translate.js';

export function RequestProgressList({ requests, selectedId, onSelect, hasActiveFilters = false, onClearFilters }) {
  if (!requests.length) {
    if (hasActiveFilters) {
      return (
        <div className="request-progress-empty">
          <h3>{tr('No matching requests')}</h3>
          <p>{tr('Try adjusting your search or status filter.')}</p>
          {onClearFilters && (
            <button type="button" className="request-progress-action" onClick={onClearFilters}>
              {tr('Clear filters')}
            </button>
          )}
        </div>
      );
    }

    return (
      <div className="request-progress-empty">
        <h3>{tr('No requests yet')}</h3>
        <p>{tr('When you submit a request, you can follow its progress here.')}</p>
        <a className="request-progress-action" href="/requests/new">{tr('Make a request')}</a>
      </div>
    );
  }

  return (
    <ul className="request-progress-list">
      {requests.map(item => (
        <li key={item.id}>
          <button
            type="button"
            className={selectedId === item.id ? 'is-selected' : ''}
            aria-current={selectedId === item.id ? 'true' : undefined}
            onClick={() => onSelect(item.id)}
          >
            <strong>{item.reference}</strong>
            <span>{tr(item.status)}</span>
            <small>{item.needs?.length ?? 0} {tr(item.needs?.length === 1 ? 'need' : 'needs')}</small>
          </button>
        </li>
      ))}
    </ul>
  );
}
