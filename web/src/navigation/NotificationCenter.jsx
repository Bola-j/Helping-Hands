import { useEffect, useMemo, useRef, useState } from 'react';
import { tr, trAttribute } from '../i18n/translate.js';

function notificationsStorageKey(email) {
  return `hh_notifications_read_${String(email ?? '').toLowerCase()}`;
}

function readReadIds(email) {
  try {
    const raw = window.localStorage.getItem(notificationsStorageKey(email));
    if (!raw) return new Set();
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? new Set(parsed) : new Set();
  } catch {
    return new Set();
  }
}

function writeReadIds(email, ids) {
  try {
    window.localStorage.setItem(notificationsStorageKey(email), JSON.stringify(Array.from(ids)));
  } catch {
    return;
  }
}

function buildDefaultNotifications(roles = []) {
  if (roles.includes('Beneficiary')) {
    return [
      {
        id: 'req-status-update',
        title: 'Request status updated',
        message: 'Your latest request is under coordinator review.',
        time: '2h ago',
        href: '/requests/progress',
      },
      {
        id: 'req-clarification-note',
        title: 'Coordinator message',
        message: 'Please check your request progress for any follow-up questions.',
        time: '1d ago',
        href: '/requests/progress',
      },
    ];
  }
  if (roles.includes('ThirdPartyRequester')) {
    return [
      {
        id: 'intake-review-update',
        title: 'Submission received',
        message: 'Your submitted intake is awaiting coordinator review.',
        time: '3h ago',
        href: '/requester/requests',
      },
    ];
  }
  return [];
}

export function NotificationCenter({ user, initialItems }) {
  const [open, setOpen] = useState(false);
  const [readIds, setReadIds] = useState(() => readReadIds(user?.email));
  const containerRef = useRef(null);

  const items = useMemo(() => {
    const source = Array.isArray(initialItems) ? initialItems : buildDefaultNotifications(user?.roles ?? []);
    return source.map(item => ({
      ...item,
      read: Boolean(item.read) || readIds.has(item.id),
    }));
  }, [initialItems, readIds, user?.roles]);

  const unreadCount = items.filter(item => !item.read).length;

  useEffect(() => {
    if (!open) return;
    function handleOutsideClick(event) {
      if (containerRef.current && !containerRef.current.contains(event.target)) {
        setOpen(false);
      }
    }
    function handleEscape(event) {
      if (event.key === 'Escape') setOpen(false);
    }
    document.addEventListener('mousedown', handleOutsideClick);
    document.addEventListener('keydown', handleEscape);
    return () => {
      document.removeEventListener('mousedown', handleOutsideClick);
      document.removeEventListener('keydown', handleEscape);
    };
  }, [open]);

  function markAsRead(id) {
    setReadIds(previous => {
      const next = new Set(previous);
      next.add(id);
      if (user?.email) writeReadIds(user.email, next);
      return next;
    });
  }

  function markAllAsRead() {
    const next = new Set(items.map(item => item.id));
    setReadIds(next);
    if (user?.email) writeReadIds(user.email, next);
  }

  return (
    <div className="notification-center" ref={containerRef}>
      <button
        type="button"
        className="notification-bell-button"
        aria-label={trAttribute('aria-label', 'Notifications')}
        aria-expanded={open}
        aria-haspopup="true"
        onClick={() => setOpen(current => !current)}
      >
        <svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false">
          <path
            fill="none"
            stroke="currentColor"
            strokeWidth="1.9"
            strokeLinecap="round"
            strokeLinejoin="round"
            d="M15 17h5l-1.4-1.4A2 2 0 0 1 18 14.2V11a6 6 0 1 0-12 0v3.2a2 2 0 0 1-.6 1.4L4 17h5m6 0a3 3 0 1 1-6 0"
          />
        </svg>
        {unreadCount > 0 && (
          <span className="notification-badge" aria-label={`${unreadCount} ${tr('unread')}`}>
            {unreadCount > 9 ? '9+' : unreadCount}
          </span>
        )}
      </button>

      {open && (
        <div className="notification-dropdown" role="region" aria-label={trAttribute('aria-label', 'Notifications')}>
          <div className="notification-dropdown-header">
            <strong>{tr('Notifications')}</strong>
            {unreadCount > 0 && (
              <button type="button" className="notification-mark-all" onClick={markAllAsRead}>
                {tr('Mark all as read')}
              </button>
            )}
          </div>

          {!items.length ? (
            <div className="notification-empty">
              <p>{tr('No notifications yet')}</p>
            </div>
          ) : (
            <ul className="notification-list">
              {items.map(item => (
                <li key={item.id} className={item.read ? 'is-read' : 'is-unread'}>
                  <a
                    href={item.href}
                    className="notification-item-link"
                    onClick={() => {
                      markAsRead(item.id);
                      setOpen(false);
                    }}
                  >
                    <div className="notification-item-top">
                      <span className="notification-item-title">
                        {!item.read && <span className="notification-unread-dot" aria-hidden="true" />}
                        {tr(item.title)}
                      </span>
                      <time>{tr(item.time)}</time>
                    </div>
                    <p>{tr(item.message)}</p>
                  </a>
                </li>
              ))}
            </ul>
          )}
        </div>
      )}
    </div>
  );
}
