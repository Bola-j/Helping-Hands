import { useState } from 'react';
import { useSession } from '../session/SessionProvider';
import { WorkspaceTopbar } from './WorkspaceTopbar';
import { WORKSPACES, hasWorkspaceRole, workspaceHostUrl } from './workspaces';
import './workspace-experience.css';

import { tr, trAttribute } from '../i18n/translate.js';
import { BrandLink } from '../BrandLink.jsx';
import { LanguageControl } from '../i18n/LanguageControl.jsx';
const ENTRY_COPY = {
  requester: {
    heading: 'Get support from approved charities',
    description: 'Ask for support for yourself or someone else, then follow the request as it moves through review.',
    steps: ['Choose the right requester account', 'Sign in separately', 'Submit a request and follow progress'],
  },
  charity: {
    heading: 'Coordinate support through your charity',
    description: 'Apply to join Helping Hands. After approval, manage services, capacity and assigned referrals.',
    steps: ['Submit your application', 'Wait for coordinator review', 'Sign in to manage approved services'],
  },
  admin: {
    heading: 'Coordinate assistance clearly',
    description: 'Review requests, match accepted needs with services, and follow reported outcomes through closure.',
    steps: ['Sign in', 'Review and match requests', 'Follow up and record decisions'],
  },
};

function WorkspaceLink({ workspace, path = '', children, className }) {
  return <a className={className} href={`${workspaceHostUrl(workspace) ?? ''}${path}`}>{children}</a>;
}

function WorkspaceEntryHeader() {
  return <header className="workspace-entry-header">
    <BrandLink className="workspace-entry-brand" />
    <nav aria-label={trAttribute("aria-label", "Public navigation")}>
      <a href="/how-it-works">{tr("How it works")}</a>
      <a href="/login">{tr("Sign in")}</a>
      <LanguageControl />
    </nav>
  </header>;
}

export function WrongWorkspace({ expected, current, roles = [], path = '/' }) {
  const { logout } = useSession();
  const [signOutError, setSignOutError] = useState('');
  const [signingOut, setSigningOut] = useState(false);
  const authorized = Object.keys(WORKSPACES).filter(key => hasWorkspaceRole(key, roles));
  const expectedAllowed = hasWorkspaceRole(expected, roles);
  const workspaceName = key => tr(WORKSPACES[key]?.label ?? 'workspace');
  const destinations = expected && roles.length === 0 ? [expected]
    : expectedAllowed ? [expected]
      : authorized;
  async function signOut() {
    setSignOutError('');
    setSigningOut(true);
    try { await logout(); }
    catch { setSignOutError(tr('We could not sign you out. Please try again.')); }
    finally { setSigningOut(false); }
  }
  return (
    <main className="workspace-entry">
      <WorkspaceEntryHeader />
      <section className="workspace-entry-panel" role="alert">
        <p className="workspace-entry-eyebrow">{tr("Workspace guidance")}</p>
        <h1>{tr(expected ? tr("This page belongs to another workspace") : tr("This account cannot use this workspace"))}</h1>
        <p>{expected
          ? tr('This page is for the {workspace} workspace. You opened it on the {current} host.').replace('{workspace}', workspaceName(expected)).replace('{current}', workspaceName(current))
          : tr('This host is for {workspace} tasks. The address does not change your account permissions.').replace('{workspace}', workspaceName(current))}</p>
        {destinations.length > 0 && <p>{roles.length ? tr('Your signed-in account is authorized for:') : tr('Open the {workspace} host to continue:').replace('{workspace}', workspaceName(expected))}</p>}
        <div className="workspace-entry-actions">
          {destinations.map(destination => <WorkspaceLink key={destination} workspace={destination} path={destination === expected ? path : ''} className="workspace-entry-button">{tr("Open")} {workspaceName(destination)} {tr("workspace")}</WorkspaceLink>)}
          {destinations.length === 0 && !roles.length && <a className="workspace-entry-button" href="/login">{tr("Sign in on this host")}</a>}
          {roles.length > 0 && <button className="workspace-entry-button secondary" type="button" disabled={signingOut} onClick={() => void signOut()}>{tr(signingOut ? tr("Signing out…") : tr("Sign out"))}</button>}
        </div>
        {signOutError && <p role="alert">{tr(signOutError)}</p>}
        <p className="workspace-entry-note">{tr("Sign-in is handled by the destination host. Access to requests and evidence is still checked by the service.")}</p>
      </section>
    </main>
  );
}

export function WrongHostRoute({ current, expected, path = '/' }) {
  const { state, refresh } = useSession();
  if (state.status === 'loading') return <main className="workspace-entry"><WorkspaceEntryHeader /><p className="workspace-entry-status" role="status">{tr("Checking your session…")}</p></main>;
  if (state.status === 'unavailable') return (
    <main className="workspace-entry"><WorkspaceEntryHeader /><section className="workspace-entry-panel"><h1>{tr("Workspace cannot be checked")}</h1><p role="alert">{tr("The session service is unavailable. Try again when it is running.")}</p><div className="workspace-entry-actions"><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>{tr("Try again")}</button><a className="workspace-entry-button secondary" href="/">{tr("Return to this workspace")}</a></div></section></main>
  );
  const roles = state.status === 'authenticated' ? state.user.roles : [];
  return <WrongWorkspace current={current} expected={expected} roles={roles} path={path} />;
}

export function HostRoleGate({ workspace, children }) {
  const { state, refresh } = useSession();
  if (state.status === 'loading') return <main className="workspace-entry"><WorkspaceEntryHeader /><p className="workspace-entry-status" role="status">{tr("Checking your session…")}</p></main>;
  if (state.status === 'unavailable') return (
    <main className="workspace-entry"><WorkspaceEntryHeader /><section className="workspace-entry-panel"><h1>{tr("Workspace cannot be checked")}</h1><p role="alert">{tr("The session service is unavailable. Try again when it is running.")}</p><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>{tr("Try again")}</button></section></main>
  );
  if (state.status !== 'authenticated') return (
    <main className="workspace-entry"><WorkspaceEntryHeader /><section className="workspace-entry-panel"><p className="workspace-entry-eyebrow">{tr(WORKSPACES[workspace].label)} {tr("workspace")}</p><h1>{tr("Sign in to use this workspace")}</h1><p>{tr("The host selects the workspace layout. It does not grant account or record access.")}</p><a className="workspace-entry-button" href="/login">{tr("Sign in")}</a></section></main>
  );
  if (state.status === 'authenticated' && !hasWorkspaceRole(workspace, state.user.roles)) {
    return <WrongWorkspace current={workspace} expected={null} roles={state.user.roles} />;
  }
  return children;
}

export function ThirdPartyRequesterGate({ children }) {
  const { state, refresh } = useSession();
  if (state.status === 'loading') return <main className="workspace-entry"><WorkspaceEntryHeader /><p className="workspace-entry-status" role="status">{tr("Checking your session…")}</p></main>;
  if (state.status === 'unavailable') return <main className="workspace-entry"><WorkspaceEntryHeader /><section className="workspace-entry-panel"><h1>{tr("Workspace cannot be checked")}</h1><p role="alert">{tr("The session service is unavailable. Try again when it is running.")}</p><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>{tr("Try again")}</button></section></main>;
  if (state.status !== 'authenticated') return <main className="workspace-entry"><WorkspaceEntryHeader /><section className="workspace-entry-panel"><h1>{tr("Sign in to use requester services")}</h1><p>{tr("Sign in with your third-party requester account to submit intakes and follow your submissions.")}</p><a className="workspace-entry-button" href="/login">{tr("Sign in")}</a></section></main>;
  if (!state.user.roles.includes('ThirdPartyRequester')) return <main className="workspace-entry"><WorkspaceEntryHeader /><section className="workspace-entry-panel" role="alert"><h1>{tr("Requester account required")}</h1><p>{tr("This journey is for a third-party requester account. Your current account does not have access to these submissions.")}</p><p>{tr("The API still checks account and record access for every request.")}</p><a className="workspace-entry-button" href="/login">{tr("Open account")}</a></section></main>;
  return children;
}

export function WorkspaceEntryPage({ workspace }) {
  const { state, refresh } = useSession();
  const copy = ENTRY_COPY[workspace];
  const config = WORKSPACES[workspace];
  if (state.status === 'loading') return <main className="workspace-entry"><WorkspaceEntryHeader /><p className="workspace-entry-status" role="status">{tr("Checking your session…")}</p></main>;
  if (state.status === 'unavailable') return (
    <main className="workspace-entry"><WorkspaceEntryHeader /><section className="workspace-entry-content"><p className="workspace-entry-eyebrow">{tr(config.label)} {tr("workspace")}</p><h1>{tr("Service temporarily unavailable")}</h1><p role="alert">{tr("We could not check your sign-in. Try again when the service is available.")}</p><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>{tr("Try again")}</button></section></main>
  );
  if (state.status === 'authenticated') {
    if (!hasWorkspaceRole(workspace, state.user.roles)) return <WrongWorkspace current={workspace} roles={state.user.roles} />;
    return (
      <main className="workspace-entry-home">
        <WorkspaceTopbar />
        <section className="workspace-entry-content">
          <p className="workspace-entry-eyebrow">{tr(config.label)} {tr("workspace")}</p>
          <h1>{tr("Welcome,")} {state.user.displayName}</h1>
          <p>{tr("Choose a service from the navigation to continue.")}</p>
          <article className="workspace-entry-panel"><h2>{tr("Account")}</h2><p><strong>{state.user.displayName}</strong></p><p>{state.user.email}</p><p>{tr("Role:")} {state.user.roles.map(tr).join('، ')}</p><a href="/login">{tr("Account and sign out")}</a></article>
        </section>
      </main>
    );
  }
  return (
    <main className="workspace-entry">
      <WorkspaceEntryHeader />
      <section className="workspace-entry-content">
        <p className="workspace-entry-eyebrow">{tr(config.label)} {tr("workspace")}</p>
        <h1>{tr(copy.heading)}</h1>
        <p className="workspace-entry-intro">{tr(copy.description)}</p>
        <ol className="workspace-entry-steps">{copy.steps.map((step, index) => <li key={step}><span>{String(index + 1).padStart(2, '0')}</span>{tr(step)}</li>)}</ol>
        <div className="workspace-entry-actions">
          {config.signUp && <a className="workspace-entry-button" href={config.signUp}>{tr(workspace === 'charity' ? tr("Apply as a charity") : tr("Choose a requester account"))}</a>}
          <a className="workspace-entry-button secondary" href={config.signIn}>{tr("Sign in")}</a>
        </div>
        <p className="workspace-entry-note">{tr("Wrong workspace? Check the address before signing in. The host helps choose the interface; it never grants access.")}</p>
      </section>
    </main>
  );
}
