import { useState } from 'react';
import { AuthShell } from './AuthShell';
import { Field, FormAlert, PasswordField, SubmitButton } from './fields';
import { validEmail } from './validation';
import { useSession } from '../session/SessionProvider';
import { authErrorMessage } from '../session/authErrorMessage';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';
import { WrongWorkspace } from '../navigation/WorkspaceExperience.jsx';
import { hasWorkspaceRole, workspaceFromHostname } from '../navigation/workspaces';

export function LoginPage() {
  const { state, login, logout } = useSession();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [errors, setErrors] = useState({});
  const [formError, setFormError] = useState('');
  const [busy, setBusy] = useState(false);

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
    const found = { email: validEmail(email), password: password ? '' : 'Enter your password.' };
    setErrors(found);
    setFormError('');
    if (found.email || found.password) {
      requestAnimationFrame(() => form.querySelector('[aria-invalid="true"]')?.focus());
      return;
    }
    setBusy(true);
    try {
      await login(email.trim(), password);
    } catch (error) {
      setFormError(authErrorMessage(error, 'login'));
    } finally {
      setPassword('');
      setBusy(false);
    }
  }

  const activeWorkspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  if (state.status === 'authenticated' && activeWorkspace && !hasWorkspaceRole(activeWorkspace, state.user.roles)) {
    return <WrongWorkspace current={activeWorkspace} roles={state.user.roles} />;
  }

  let body;
  if (state.status === 'loading') {
    body = <p>Checking your session…</p>;
  } else if (state.status === 'authenticated') {
    return (
      <main className="auth-page auth-workspace-page">
        <WorkspaceTopbar />
        <section className="auth-workspace-content" aria-labelledby="signedin-heading">
          <p className="auth-workspace-eyebrow">Your workspace</p>
          <h1 id="signedin-heading">Welcome, {state.user.displayName}</h1>
          <p className="auth-workspace-intro">Choose a service from the navigation to continue.</p>
          <article className="auth-workspace-account">
            <h2>Account</h2>
            <p><strong>{state.user.displayName}</strong></p>
            <p>{state.user.email}</p>
            {state.user.roles.length > 0 && <p>Role: {state.user.roles.join(', ')}</p>}
            <button type="button" className="auth-button auth-button-quiet auth-account-signout" onClick={onSignOut} disabled={busy}>
              {busy ? 'Signing out…' : 'Sign out'}
            </button>
          </article>
          <FormAlert>{formError}</FormAlert>
        </section>
      </main>
    );
  } else {
    body = (
      <form onSubmit={onSubmit} noValidate>
        <h2>Your account</h2>
        {state.status === 'unavailable' && (
          <p className="auth-notice">
            The service could not be reached. Check that the local services are running, then sign in.
          </p>
        )}
        <FormAlert>{formError}</FormAlert>
        <Field id="email" type="email" label="Email" autoComplete="username" required
          value={email} error={errors.email}
          onChange={v => { setEmail(v); setErrors(e => ({ ...e, email: '' })); }} />
        <PasswordField id="password" label="Password" autoComplete="current-password"
          value={password} error={errors.password}
          onChange={v => { setPassword(v); setErrors(e => ({ ...e, password: '' })); }} />
        <SubmitButton busy={busy} label="Sign in" busyLabel="Signing in…" />
        <p className="auth-switch">
          New here? <a href="/register/beneficiary">Create an account</a> or <a href="/register/charity">register a charity</a>.
        </p>
      </form>
    );
  }

  return <AuthShell active="login">{body}</AuthShell>;
}
