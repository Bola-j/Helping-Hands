import { useSession } from '../session/SessionProvider';
import { CoordinatorRequestReviewWorkspace } from './CoordinatorRequestReviewWorkspace';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function CoordinatorRequestReviewPage() {
  const { state, request } = useSession();
  return <main className="request-review-page">
    <WorkspaceTopbar />
    <section className="request-review-content">
      {state.status === 'loading' && <p role="status">{tr("Checking your session…")}</p>}
      {state.status === 'unavailable' && <p role="alert" className="request-review-error">{tr("The session service is unavailable. Try again when it is running.")}</p>}
      {state.status === 'anonymous' && <><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with a coordinator or administrator account to review requests.")}</p><a href="/login">{tr("Go to sign in")}</a></>}
      {state.status === 'authenticated' && !state.user.roles.some(role => ['Coordinator', 'Administrator'].includes(role)) && <><h1>{tr("Access not available")}</h1><p>{tr("This workspace is for coordinators and administrators.")}</p><a href="/">{tr("Return home")}</a></>}
      {state.status === 'authenticated' && state.user.roles.some(role => ['Coordinator', 'Administrator'].includes(role)) && <CoordinatorRequestReviewWorkspace request={request} user={state.user} />}
    </section>
  </main>;
}
