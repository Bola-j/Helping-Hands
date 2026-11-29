import { useContext, useEffect, useState } from 'react';
import { SessionContext } from '../session/SessionContext';

const ANONYMOUS_SESSION_STATE = { status: 'anonymous' };

export function workspaceLinks(roles = []) {
  const links = [];
  if (roles.includes('Beneficiary')) links.push(['/requests/new', 'Request support'], ['/requests/progress', 'My request progress']);
  if (roles.includes('RecipientRepresentative')) links.push(
    ['/charity/application', 'Your application'], ['/charity/services', 'Services and capacity'],
    ['/charity/referrals', 'Assigned referrals'],
  );
  if (roles.some(role => ['Coordinator', 'Administrator'].includes(role))) links.push(
    ['/coordinator/requests', 'Assistance requests'], ['/coordinator/matching', 'Match and refer'],
    ['/coordinator/follow-up', 'Follow-up and closure'], ['/coordinator/standards', 'Service standards'],
    ['/coordinator/applications', 'Charity applications'],
  );
  if (roles.length) links.push(['/login', 'Account']);
  return links;
}

export function WorkspaceTopbar() {
  const session = useContext(SessionContext);
  const state = session?.state ?? ANONYMOUS_SESSION_STATE;
  const [cachedRoles, setCachedRoles] = useState(readCachedRoles);
  const currentPath = typeof window === 'undefined' ? '/' : window.location.pathname.replace(/\/+$/, '') || '/';
  const loadingRoles = currentPath.startsWith('/coordinator/') ? ['Coordinator']
    : currentPath.startsWith('/charity/') ? ['RecipientRepresentative']
      : currentPath.startsWith('/requests/') ? ['Beneficiary'] : [];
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
        {workspaceLinks(roles).map(([href, label]) => {
          const active = currentPath === href || currentPath.startsWith(`${href}/`);
          return <a href={href} key={href} className={active ? 'is-active' : undefined} aria-current={active ? 'page' : undefined}>{label}</a>;
        })}
        {state.status !== 'authenticated' && <a href="/login">Sign in</a>}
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
