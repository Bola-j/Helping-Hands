import { useSession } from '../session/SessionProvider';
import { CharityReferralWorkspace } from './CharityReferralWorkspace.jsx';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function CharityReferralPage() {
  const { state, request } = useSession();
  const representative = state.status === 'authenticated' && state.user.roles.includes('RecipientRepresentative');
  return <main className="charity-referrals-page"><WorkspaceTopbar /><section className="charity-referrals-content">
    {state.status === 'loading' && <p role="status">{tr("Checking your session…")}</p>}
    {state.status === 'unavailable' && <p role="alert" className="charity-referrals-alert">{tr("The session service is unavailable. Try again when it is running.")}</p>}
    {state.status === 'anonymous' && <><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with an active charity representative account to manage assigned referrals.")}</p><a href="/login">{tr("Go to sign in")}</a></>}
    {state.status === 'authenticated' && !representative && <><h1>{tr("Charity access required")}</h1><p>{tr("This workspace is for charity representatives.")}</p><a href="/">{tr("Return home")}</a></>}
    {representative && <CharityReferralWorkspace request={request} user={state.user} />}
  </section></main>;
}
