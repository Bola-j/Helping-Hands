import { useState } from 'react';
import { useSession } from '../session/SessionProvider';
import { WorkspaceTopbar } from './WorkspaceTopbar';
import { WORKSPACES, hasWorkspaceRole, workspaceHostUrl } from './workspaces';
import './workspace-experience.css';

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
  return <a className={className} href={`${workspaceHostUrl(workspace)}${path}`}>{children}</a>;
}

export function WrongWorkspace({ expected, current, roles = [], path = '/' }) {
  const { logout } = useSession();
  const [signOutError, setSignOutError] = useState('');
  const [signingOut, setSigningOut] = useState(false);
  const authorized = Object.keys(WORKSPACES).filter(key => hasWorkspaceRole(key, roles));
  const expectedAllowed = hasWorkspaceRole(expected, roles);
  const destinations = expected && roles.length === 0 ? [expected]
    : expectedAllowed ? [expected]
      : authorized;
  async function signOut() {
    setSignOutError('');
    setSigningOut(true);
    try { await logout(); }
    catch { setSignOutError('We could not sign you out. Please try again.'); }
    finally { setSigningOut(false); }
  }
  return (
    <main className="workspace-entry">
      <header className="workspace-entry-header"><a href="/" className="workspace-entry-brand">Helping Hands</a></header>
      <section className="workspace-entry-panel" role="alert">
        <p className="workspace-entry-eyebrow">Workspace guidance</p>
        <h1>{expected ? 'This page belongs to another workspace' : 'This account cannot use this workspace'}</h1>
        <p>{expected
          ? `This page is for the ${WORKSPACES[expected].label.toLowerCase()} workspace. You opened it on the ${WORKSPACES[current].label.toLowerCase()} host.`
          : `This host is for ${WORKSPACES[current].label.toLowerCase()} tasks. The address does not change your account permissions.`}</p>
        {destinations.length > 0 && <p>{roles.length ? 'Your signed-in account is authorized for:' : `Open the ${WORKSPACES[expected].label.toLowerCase()} host to continue:`}</p>}
        <div className="workspace-entry-actions">
          {destinations.map(destination => <WorkspaceLink key={destination} workspace={destination} path={destination === expected ? path : ''} className="workspace-entry-button">Open {WORKSPACES[destination].label} workspace</WorkspaceLink>)}
          {destinations.length === 0 && !roles.length && <a className="workspace-entry-button" href="/login">Sign in on this host</a>}
          {roles.length > 0 && <button className="workspace-entry-button secondary" type="button" disabled={signingOut} onClick={() => void signOut()}>{signingOut ? 'Signing out…' : 'Sign out'}</button>}
        </div>
        {signOutError && <p role="alert">{signOutError}</p>}
        <p className="workspace-entry-note">Sign-in is handled by the destination host. Access to requests and evidence is still checked by the service.</p>
      </section>
    </main>
  );
}

export function WrongHostRoute({ current, expected, path = '/' }) {
  const { state, refresh } = useSession();
  if (state.status === 'loading') return <main className="workspace-entry"><p className="workspace-entry-status" role="status">Checking your session…</p></main>;
  if (state.status === 'unavailable') return (
    <main className="workspace-entry"><section className="workspace-entry-panel"><h1>Workspace cannot be checked</h1><p role="alert">The session service is unavailable. Try again when it is running.</p><div className="workspace-entry-actions"><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>Try again</button><a className="workspace-entry-button secondary" href="/">Return to this workspace</a></div></section></main>
  );
  const roles = state.status === 'authenticated' ? state.user.roles : [];
  return <WrongWorkspace current={current} expected={expected} roles={roles} path={path} />;
}

export function HostRoleGate({ workspace, children }) {
  const { state, refresh } = useSession();
  if (state.status === 'loading') return <main className="workspace-entry"><p className="workspace-entry-status" role="status">Checking your session…</p></main>;
  if (state.status === 'unavailable') return (
    <main className="workspace-entry"><section className="workspace-entry-panel"><h1>Workspace cannot be checked</h1><p role="alert">The session service is unavailable. Try again when it is running.</p><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>Try again</button></section></main>
  );
  if (state.status !== 'authenticated') return (
    <main className="workspace-entry"><header className="workspace-entry-header"><a href="/" className="workspace-entry-brand">Helping Hands</a></header><section className="workspace-entry-panel"><p className="workspace-entry-eyebrow">{WORKSPACES[workspace].label} workspace</p><h1>Sign in to use this workspace</h1><p>The host selects the workspace layout. It does not grant account or record access.</p><a className="workspace-entry-button" href="/login">Sign in</a></section></main>
  );
  if (state.status === 'authenticated' && !hasWorkspaceRole(workspace, state.user.roles)) {
    return <WrongWorkspace current={workspace} expected={null} roles={state.user.roles} />;
  }
  return children;
}

export function ThirdPartyRequesterGate({ children }) {
  const { state, refresh } = useSession();
  if (state.status === 'loading') return <main className="workspace-entry"><p className="workspace-entry-status" role="status">Checking your session…</p></main>;
  if (state.status === 'unavailable') return <main className="workspace-entry"><section className="workspace-entry-panel"><h1>Workspace cannot be checked</h1><p role="alert">The session service is unavailable. Try again when it is running.</p><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>Try again</button></section></main>;
  if (state.status !== 'authenticated') return <main className="workspace-entry"><section className="workspace-entry-panel"><h1>Sign in to use requester services</h1><p>Sign in with your third-party requester account to submit intakes and follow your submissions.</p><a className="workspace-entry-button" href="/login">Sign in</a></section></main>;
  if (!state.user.roles.includes('ThirdPartyRequester')) return <main className="workspace-entry"><section className="workspace-entry-panel" role="alert"><h1>Requester account required</h1><p>This journey is for a third-party requester account. Your current account does not have access to these submissions.</p><p>The API still checks account and record access for every request.</p><a className="workspace-entry-button" href="/login">Open account</a></section></main>;
  return children;
}

export function WorkspaceEntryPage({ workspace }) {
  const { state, refresh } = useSession();
  const copy = ENTRY_COPY[workspace];
  const config = WORKSPACES[workspace];
  if (state.status === 'loading') return <main className="workspace-entry"><p className="workspace-entry-status" role="status">Checking your session…</p></main>;
  if (state.status === 'unavailable') return (
    <main className="workspace-entry"><p className="workspace-entry-eyebrow">{config.label} workspace</p><h1>Service temporarily unavailable</h1><p role="alert">We could not check your sign-in. Try again when the service is available.</p><button className="workspace-entry-button" type="button" onClick={() => void refresh()}>Try again</button></main>
  );
  if (state.status === 'authenticated') {
    if (!hasWorkspaceRole(workspace, state.user.roles)) return <WrongWorkspace current={workspace} roles={state.user.roles} />;
    return (
      <main className="workspace-entry-home">
        <WorkspaceTopbar />
        <section className="workspace-entry-content">
          <p className="workspace-entry-eyebrow">{config.label} workspace</p>
          <h1>Welcome, {state.user.displayName}</h1>
          <p>Choose a service from the navigation to continue.</p>
          <article className="workspace-entry-panel"><h2>Account</h2><p><strong>{state.user.displayName}</strong></p><p>{state.user.email}</p><p>Role: {state.user.roles.join(', ')}</p><a href="/login">Account and sign out</a></article>
        </section>
      </main>
    );
  }
  return (
    <main className="workspace-entry">
      <header className="workspace-entry-header"><a href="/" className="workspace-entry-brand">Helping Hands</a><nav aria-label="Public navigation"><a href="/how-it-works">How it works</a><a href="/login">Sign in</a></nav></header>
      <section className="workspace-entry-content">
        <p className="workspace-entry-eyebrow">{config.label} workspace</p>
        <h1>{copy.heading}</h1>
        <p className="workspace-entry-intro">{copy.description}</p>
        <ol className="workspace-entry-steps">{copy.steps.map((step, index) => <li key={step}><span>{String(index + 1).padStart(2, '0')}</span>{step}</li>)}</ol>
        <div className="workspace-entry-actions">
          {config.signUp && <a className="workspace-entry-button" href={config.signUp}>{workspace === 'charity' ? 'Apply as a charity' : 'Choose a requester account'}</a>}
          <a className="workspace-entry-button secondary" href={config.signIn}>Sign in</a>
        </div>
        <p className="workspace-entry-note">Wrong workspace? Check the address before signing in. The host helps choose the interface; it never grants access.</p>
      </section>
    </main>
  );
}
