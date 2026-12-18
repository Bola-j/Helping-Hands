import { useSession } from '../session/SessionProvider';
import { CharityServicesWorkspace } from './CharityServicesWorkspace.jsx';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function CharityServicesPage() {
  const { state, request } = useSession();
  return <main className="charity-services-page">
    <WorkspaceTopbar />
    <section className="charity-services-content">
      {state.status === 'loading' && <p role="status">{tr("Checking your session…")}</p>}
      {state.status === 'unavailable' && <p role="alert" className="charity-services-error">{tr("The session service is unavailable. Try again when it is running.")}</p>}
      {state.status === 'anonymous' && <><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with your charity representative account to manage supported services and capacity.")}</p><a href="/login">{tr("Go to sign in")}</a></>}
      {state.status === 'authenticated' && !state.user.roles.includes('RecipientRepresentative') && <><h1>{tr("Charity access required")}</h1><p>{tr("This workspace is for charity representatives.")}</p><a href="/">{tr("Return home")}</a></>}
      {state.status === 'authenticated' && state.user.roles.includes('RecipientRepresentative') && <CharityServicesWorkspace request={request} user={state.user} />}
    </section>
  </main>;
}
