import { useState } from 'react';
import { AuthShell } from './AuthShell';
import { Field, FormAlert, PasswordField, SubmitButton } from './fields';
import { validEmail } from './validation';
import { useSession } from '../session/SessionProvider';
import { authErrorMessage } from '../session/authErrorMessage';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';
import { TaskCards } from '../navigation/TaskCards';
import { WrongWorkspace } from '../navigation/WorkspaceExperience';
import { hasWorkspaceRole, workspaceForRoles, workspaceFromHostname, workspaceHostUrl, WORKSPACES } from '../navigation/workspaces';

import { tr, trAttribute } from '../i18n/translate.js';
const ROLE_NAMES = {
  Beneficiary: 'Requester',
  ThirdPartyRequester: 'Requester',
  RecipientRepresentative: 'Charity representative',
};

export function LoginPage() {
  const { state, login, logout } = useSession();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [errors, setErrors] = useState({});
  const [formError, setFormError] = useState('');
  const [busy, setBusy] = useState(false);
  const redirectedWorkspace = typeof window === 'undefined'
    ? null
    : new URLSearchParams(window.location.search).get('workspaceRedirect');
  const redirectedWorkspaceConfig = redirectedWorkspace && Object.prototype.hasOwnProperty.call(WORKSPACES, redirectedWorkspace)
    ? WORKSPACES[redirectedWorkspace]
    : null;

  async function onSignOut() {
    if (busy) return;
    setBusy(true);
    setFormError('');
    try {
      await logout();
    } catch {
      setFormError('Sign out did not complete. Try again.');
    } finally {
      setBusy(false);
    }
  }

  async function onSubmit(event) {
    event.preventDefault();
    if (busy) return;
    const form = event.currentTarget;
    const found = { email: validEmail(email), password: password ? '' : tr("Enter your password.") };
    setErrors(found);
    setFormError('');
    if (found.email || found.password) {
      requestAnimationFrame(() => form.querySelector('[aria-invalid="true"]')?.focus());
      return;
    }
    setBusy(true);
    try {
      const user = await login(email.trim(), password);
      const currentWorkspace = workspaceFromHostname(window.location.hostname);
      const destinationWorkspace = workspaceForRoles(user?.roles ?? [], currentWorkspace);
      const hostUrl = destinationWorkspace && destinationWorkspace !== currentWorkspace
        ? workspaceHostUrl(destinationWorkspace)
        : null;
      if (hostUrl) {
        const destination = new URL('/login', hostUrl);
        destination.searchParams.set('workspaceRedirect', destinationWorkspace);
        window.location.assign(destination.href);
        return;
      }
    } catch (error) {
      setFormError(authErrorMessage(error, 'login'));
    } finally {
      setPassword('');
      setBusy(false);
    }
  }

  let body;
  if (state.status === 'loading') {
    body = <p role="status">{tr("Checking your session…")}</p>;
  } else if (state.status === 'authenticated') {
    const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
    if (workspace && !hasWorkspaceRole(workspace, state.user.roles)) {
      return <WrongWorkspace current={workspace} roles={state.user.roles} />;
    }
    return (
      <main className="auth-page auth-workspace-page">
        <WorkspaceTopbar />
        <section className="auth-workspace-content" aria-labelledby="signedin-heading">
          <h1 id="signedin-heading">{tr("Welcome,")} {state.user.displayName}</h1>
          <p className="auth-workspace-intro">{tr("What would you like to do?")}</p>
          <TaskCards roles={state.user.roles} />
          <article className="auth-workspace-account">
            <h2>{tr("Account")}</h2>
            <p><strong>{state.user.displayName}</strong></p>
            <p>{state.user.email}</p>
            {state.user.roles.length > 0 && <p>{tr("Role:")} {state.user.roles.map(role => ROLE_NAMES[role] ?? role).join(', ')}</p>}
            <button type="button" className="auth-button auth-button-quiet auth-account-signout" onClick={onSignOut} disabled={busy}>
              {busy ? tr("Signing out…") : tr("Sign out")}
            </button>
          </article>
          <FormAlert>{tr(formError)}</FormAlert>
        </section>
      </main>
    );
  } else {
    body = (
      <form onSubmit={onSubmit} noValidate>
        {state.status === 'unavailable' && (
          <p className="auth-notice">{tr("We can’t reach the service right now. Please try again in a moment.")}</p>
        )}
        {redirectedWorkspaceConfig && (
          <p className="auth-notice" role="status">
            {tr("Your signed-in account is authorized for:")} {tr(redirectedWorkspaceConfig.label)}. {tr("Sign in to use this workspace")}.
          </p>
        )}
        <FormAlert>{tr(formError)}</FormAlert>
        <Field id="email" type="email" label={trAttribute("label", "Email")} autoComplete="username" required
          value={email} error={errors.email}
          onChange={v => { setEmail(v); setErrors(e => ({ ...e, email: '' })); }} />
        <PasswordField id="password" label={trAttribute("label", "Password")} autoComplete="current-password"
          value={password} error={errors.password}
          onChange={v => { setPassword(v); setErrors(e => ({ ...e, password: '' })); }} />
        <SubmitButton busy={busy} label={trAttribute("label", "Sign in")} busyLabel={trAttribute("busyLabel", "Signing in…")} />
        <p className="auth-switch">
          {tr("New here?")} <a href="/register">{tr("Register")}</a>.
        </p>
      </form>
    );
  }

  return <AuthShell active="login">{body}</AuthShell>;
}
