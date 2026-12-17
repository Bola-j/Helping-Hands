import { useSession } from '../session/SessionProvider';
import { BeneficiaryRequestProgressWorkspace } from './BeneficiaryRequestProgressWorkspace.jsx';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function BeneficiaryRequestProgressPage() {
  const { state, request } = useSession();
  const beneficiary = state.status === 'authenticated' && state.user.roles.includes('Beneficiary');
  return <main className="request-progress-page">
    <WorkspaceTopbar />
    <section className="request-progress-content">
      {state.status === 'loading' && <p role="status">{tr("Checking your session…")}</p>}
      {state.status === 'unavailable' && <p role="alert" className="request-progress-error">{tr("The session service is unavailable. Try again when it is running.")}</p>}
      {state.status === 'anonymous' && <><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with your beneficiary account to see your request progress.")}</p><a href="/login">{tr("Go to sign in")}</a></>}
      {state.status === 'authenticated' && !beneficiary && <><h1>{tr("Beneficiary access required")}</h1><p>{tr("This page only shows requests linked to a beneficiary account.")}</p><a href="/">{tr("Return home")}</a></>}
      {beneficiary && <BeneficiaryRequestProgressWorkspace request={request} user={state.user} />}
    </section>
  </main>;
}
