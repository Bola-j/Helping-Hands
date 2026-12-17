import { useSession } from '../session/SessionProvider';
import { CoordinatorMatchingWorkspace } from './CoordinatorMatchingWorkspace.jsx';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function CoordinatorMatchingPage() {
  const { state, request } = useSession();
  const allowed = state.status === 'authenticated' && state.user.roles.some(role => ['Coordinator', 'Administrator'].includes(role));
  return <main className="matching-page">
    <WorkspaceTopbar />
    <section className="matching-content">
      <p className="matching-eyebrow">{tr("Coordinator workspace")}</p>
      {state.status === 'loading' && <p role="status">{tr("Checking your session…")}</p>}
      {state.status === 'unavailable' && <p role="alert" className="matching-error">{tr("The session service is unavailable. Try again when it is running.")}</p>}
      {state.status === 'anonymous' && <><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with a coordinator or administrator account to match requests.")}</p><a href="/login">{tr("Go to sign in")}</a></>}
      {state.status === 'authenticated' && !allowed && <><h1>{tr("Access not available")}</h1><p>{tr("This workspace is for coordinators and administrators.")}</p><a href="/">{tr("Return home")}</a></>}
      {allowed && <CoordinatorMatchingWorkspace request={request} user={state.user} />}
    </section>
  </main>;
}
