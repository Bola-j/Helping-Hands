import { useContext, useEffect, useState } from 'react';
import { SessionContext } from '../session/SessionContext';
import { workspaceFromHostname } from './workspaces';

const ANONYMOUS_SESSION_STATE = { status: 'anonymous' };

export function workspaceLinks(roles = [], workspace = null) {
  const links = [];
  if ((!workspace || workspace === 'requester') && roles.includes('Beneficiary')) links.push(['/requests/new', 'Request support'], ['/requests/progress', 'My request progress']);
  if ((!workspace || workspace === 'requester') && roles.includes('ThirdPartyRequester')) links.push(['/requester/intakes/new', 'Requester intake'], ['/requester/requests', 'My requests']);
  if ((!workspace || workspace === 'charity') && roles.includes('RecipientRepresentative')) links.push(
    ['/charity/application', 'Your application'], ['/charity/services', 'Services and capacity'],
    ['/charity/referrals', 'Assigned referrals'],
  );
  if ((!workspace || workspace === 'admin') && roles.some(role => ['Coordinator', 'Administrator'].includes(role))) links.push(
    ['/coordinator/requests', 'Assistance requests'], ['/coordinator/matching', 'Match and refer'],
    ['/coordinator/follow-up', 'Follow-up and closure'], ['/coordinator/standards', 'Service standards'],
    ['/coordinator/applications', 'Charity applications'],
  );
  if (roles.length) links.push(['/login', 'Account']);
  return links;
}

const REQUESTER_LABELS_AR = {
  'Request support': 'طلب المساعدة',
  'My request progress': 'تقدم طلباتي',
  'Requester intake': 'طلب المساعدة',
  'My requests': 'طلباتي',
  Account: 'الحساب',
};

export function WorkspaceTopbar({ locale = 'en', onLocaleChange }) {
  const session = useContext(SessionContext);
  const state = session?.state ?? ANONYMOUS_SESSION_STATE;
  const [cachedRoles, setCachedRoles] = useState(readCachedRoles);
  const currentPath = typeof window === 'undefined' ? '/' : window.location.pathname.replace(/\/+$/, '') || '/';
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  const loadingRoles = currentPath.startsWith('/coordinator/') ? ['Coordinator']
    : currentPath.startsWith('/charity/') ? ['RecipientRepresentative']
      : currentPath.startsWith('/requests/') ? ['Beneficiary']
        : currentPath.startsWith('/requester/') ? ['ThirdPartyRequester'] : [];
  const roles = state.status === 'authenticated' ? (state.user?.roles ?? [])
    : state.status === 'loading' ? (cachedRoles.length ? cachedRoles : loadingRoles) : cachedRoles;

  useEffect(() => {
    if (!session) return;
    if (state.status === 'authenticated') {
      setCachedRoles(state.user.roles);
      try { window.sessionStorage.setItem('helping-hands-workspace-roles', JSON.stringify(state.user.roles)); } catch { /* Navigation still works without storage. */ }
    } else if (state.status === 'anonymous') {
      setCachedRoles([]);
      try { window.sessionStorage.removeItem('helping-hands-workspace-roles'); } catch { /* Storage may be disabled. */ }
    }
  }, [state]);

  return <>
    <header className="workspace-topbar">
      <a className="workspace-brand" href="/" aria-label="Helping Hands home">Helping Hands</a>
      <nav aria-label="Workspace services">
        {workspaceLinks(roles, workspace).map(([href, label]) => {
          const active = currentPath === href || currentPath.startsWith(`${href}/`);
          const renderedLabel = locale === 'ar' ? REQUESTER_LABELS_AR[label] ?? label : label;
          return <a href={href} key={href} className={active ? 'is-active' : undefined} aria-current={active ? 'page' : undefined}>{renderedLabel}</a>;
        })}
        {state.status !== 'authenticated' && <a href="/login">{locale === 'ar' ? 'تسجيل الدخول' : 'Sign in'}</a>}
        {onLocaleChange && <button type="button" className="workspace-language-toggle" aria-label={locale === 'ar' ? 'Change language to English' : 'Change language to Arabic'} onClick={() => onLocaleChange(locale === 'ar' ? 'en' : 'ar')}>{locale === 'ar' ? 'English' : 'العربية'}</button>}
      </nav>
    </header>
  </>;
}

function readCachedRoles() {
  try {
    if (typeof window === 'undefined') return [];
    const roles = JSON.parse(window.sessionStorage.getItem('helping-hands-workspace-roles') || '[]');
    return Array.isArray(roles) ? roles.filter(role => typeof role === 'string') : [];
  } catch {
    return [];
  }
}
