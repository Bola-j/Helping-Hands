import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function ApplicationShell({ children }) {
  return <main className="application-page"><WorkspaceTopbar /><section className="application-content">{children}</section></main>;
}

export function ApplicationGate({ state, allowedRoles, children, prompt }) {
  if (state.status === 'loading') return <ApplicationShell><p role="status">{tr("Checking your session…")}</p></ApplicationShell>;
  if (state.status === 'unavailable') return <ApplicationShell><p role="alert">{tr("The session service is unavailable. Try again when it is running.")}</p></ApplicationShell>;
  if (state.status === 'anonymous') return <ApplicationShell><h1>{tr("Sign in required")}</h1><p>{prompt}</p><a href="/login">{tr("Go to sign in")}</a></ApplicationShell>;
  if (!state.user.roles.some(role => allowedRoles.includes(role))) return <ApplicationShell><h1>{tr("Access not available")}</h1><p>{tr("Your account cannot open this page.")}</p><a href="/">{tr("Return home")}</a></ApplicationShell>;
  return children;
}
