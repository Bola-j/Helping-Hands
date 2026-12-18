import { useSession } from '../session/SessionProvider';
import { BeneficiaryRequestWorkspace } from './BeneficiaryRequestWorkspace.jsx';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';

import { tr, trAttribute } from '../i18n/translate.js';
export function BeneficiaryRequestPage() {
  const { state, request } = useSession();
  return <main className="beneficiary-request-page">
    <WorkspaceTopbar />
    <section className="beneficiary-request-content">
      {state.status === 'loading' && <p role="status">{tr("Checking your session…")}</p>}
      {state.status === 'unavailable' && <p role="alert" className="beneficiary-request-error">{tr("The service is unavailable. Check that the local services are running, then try again.")}</p>}
      {state.status === 'anonymous' && <><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with your beneficiary account to make a request.")}</p><a href="/login">{tr("Go to sign in")}</a></>}
      {state.status === 'authenticated' && !state.user.roles.includes('Beneficiary') && <><h1>{tr("Beneficiary access required")}</h1><p>{tr("This form is for signed-in beneficiaries.")}</p><a href="/">{tr("Return home")}</a></>}
      {state.status === 'authenticated' && state.user.roles.includes('Beneficiary') && <BeneficiaryRequestWorkspace request={request} user={state.user} />}
    </section>
  </main>;
}
