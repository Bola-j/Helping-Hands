import { useSession } from '../session/SessionProvider';
import { CoordinatorFollowUpClosureWorkspace } from './CoordinatorFollowUpClosureWorkspace.jsx';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function CoordinatorFollowUpClosurePage() {
  const { state, request } = useSession();
  const coordinator = state.status === 'authenticated' && state.user.roles.some(role => ['Coordinator', 'Administrator'].includes(role));
  return <main className="follow-up-page">
    <WorkspaceTopbar />
    <section className="follow-up-content">
      {state.status === 'loading' && <p role="status">{tr("Checking your session…")}</p>}
      {state.status === 'unavailable' && <p role="alert" className="follow-up-error">{tr("The session service is unavailable. Try again when it is running.")}</p>}
      {state.status === 'anonymous' && <><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with a coordinator or administrator account to follow up and close requests.")}</p><a href="/login">{tr("Go to sign in")}</a></>}
      {state.status === 'authenticated' && !coordinator && <><h1>{tr("Access not available")}</h1><p>{tr("This workspace is for coordinators and administrators.")}</p><a href="/">{tr("Return home")}</a></>}
      {coordinator && <CoordinatorFollowUpClosureWorkspace request={request} user={state.user} />}
    </section>
  </main>;
}
