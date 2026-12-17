import { useSession } from '../session/SessionProvider';
import { CoordinatorStandardsWorkspace } from './CoordinatorStandardsWorkspace';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';
import './catalog.css';

import { tr, trAttribute } from '../i18n/translate.js';
export function CoordinatorStandardsPage() {
  const { state, request } = useSession();
  if (state.status === 'loading') return <CatalogShell><p role="status">{tr("Checking your session…")}</p></CatalogShell>;
  if (state.status === 'unavailable') return <CatalogShell><p role="alert">{tr("The session service is unavailable. Try again when it is running.")}</p></CatalogShell>;
  if (state.status === 'anonymous') return <CatalogShell><h1>{tr("Sign in required")}</h1><p>{tr("Sign in with a coordinator or administrator account to manage standards.")}</p><a href="/login">{tr("Go to sign in")}</a></CatalogShell>;
  if (!state.user.roles.some(role => ['Coordinator', 'Administrator'].includes(role))) return <CatalogShell><h1>{tr("Access not available")}</h1><p>{tr("This workspace is for coordinators and administrators.")}</p><a href="/">{tr("Return home")}</a></CatalogShell>;
  return <CoordinatorStandardsWorkspace request={request} />;
}

function CatalogShell({ children }) {
  return <main className="catalog-page"><WorkspaceTopbar /><section className="catalog-content">{children}</section></main>;
}
