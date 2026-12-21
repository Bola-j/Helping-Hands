import { useContext } from 'react';
import { SessionContext } from '../session/SessionContext';
import { workspaceFromHostname } from './workspaces';
import { getLocale } from '../i18n/translate.js';
import { tr, trAttribute } from '../i18n/translate.js';
import { BrandLink } from '../BrandLink.jsx';
import { LanguageControl } from '../i18n/LanguageControl.jsx';
import { NotificationCenter } from './NotificationCenter.jsx';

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

export function WorkspaceTopbar({ locale, onLocaleChange }) {
  locale ??= getLocale();
  const session = useContext(SessionContext);
  const state = session?.state ?? ANONYMOUS_SESSION_STATE;
  const currentPath = typeof window === 'undefined' ? '/' : window.location.pathname.replace(/\/+$/, '') || '/';
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  const roles = state.status === 'authenticated' ? (state.user?.roles ?? []) : [];

  return <>
    <header className="workspace-topbar">
      <BrandLink className="workspace-brand" />
      <nav aria-label={trAttribute("aria-label", "Workspace services")}>
        {workspaceLinks(roles, workspace).map(([href, label]) => {
          const active = currentPath === href || currentPath.startsWith(`${href}/`);
          return <a href={href} key={href} className={active ? 'is-active' : undefined} aria-current={active ? 'page' : undefined}>{tr(label)}</a>;
        })}
        {state.status === 'authenticated' && <NotificationCenter user={state.user} />}
        {state.status !== 'authenticated' && <a href="/login">{tr('Sign in')}</a>}
        <LanguageControl />
      </nav>
    </header>
  </>;
}

