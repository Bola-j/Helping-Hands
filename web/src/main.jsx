import { SessionProvider } from './session/SessionProvider';
import React from 'react';
import { createRoot } from 'react-dom/client';
import './site.css';
import { DemoPage } from './DemoPage.jsx';
import { BeneficiarySignupPage } from './auth/BeneficiarySignupPage.jsx';
import { CharitySignupPage } from './auth/CharitySignupPage.jsx';
import { LoginPage } from './auth/LoginPage.jsx';
import { RegisterPage } from './auth/RegisterPage.jsx';
import { PublicNav } from './auth/PublicNav.jsx';
import { CoordinatorStandardsPage } from './coordinator/CoordinatorStandardsPage.jsx';
import { CharityApplicationPage } from './applications/CharityApplicationPage.jsx';
import { CoordinatorApplicationsPage } from './applications/CoordinatorApplicationsPage.jsx';
import './applications/applications.css';
import { CoordinatorRequestReviewPage } from './requests/CoordinatorRequestReviewPage.jsx';
import './requests/request-review.css';
import { CoordinatorFollowUpClosurePage } from './requests/CoordinatorFollowUpClosurePage.jsx';
import './requests/follow-up-closure.css';
import { BeneficiaryRequestPage } from './requests/BeneficiaryRequestPage.jsx';
import './requests/beneficiary-request.css';
import { CharityServicesPage } from './recipients/CharityServicesPage.jsx';
import './recipients/charity-services.css';
import { CoordinatorMatchingPage } from './referrals/CoordinatorMatchingPage.jsx';
import './referrals/matching.css';
import { BeneficiaryRequestProgressPage } from './progress/BeneficiaryRequestProgressPage.jsx';
import { ThirdPartyRequesterSignupPage } from './auth/ThirdPartyRequesterSignupPage.jsx';
import { RequesterIntakePage } from './requester/RequesterIntakePage.jsx';
import { RequesterRequestsPage } from './requester/RequesterRequestsPage.jsx';
import './progress/request-progress.css';
import { CharityReferralPage } from './charity-referrals/CharityReferralPage.jsx';
import './charity-referrals/charity-referrals.css';
import './navigation/workspace-navigation.css';
import './ui-system.css';
import { workspaceFromHostname, workspaceForPath } from './navigation/workspaces';
import { HostRoleGate, ThirdPartyRequesterGate, WorkspaceEntryPage, WrongHostRoute } from './navigation/WorkspaceExperience.jsx';
import { BrandLink } from './BrandLink.jsx';

import { tr } from './i18n/translate.js';
import { getLocale, persistLocale } from './i18n/translate.js';

persistLocale(getLocale());
function HomePage() {
  return (
    <main className="page">
      <header className="topbar">
        <BrandLink />
        <PublicNav />
      </header>
      <section className="hero">
        <p className="eyebrow">{tr("Community care, coordinated")}</p>
        <h1>{tr("Coordinate requests for assistance.")}</h1>
        <p>{tr("Helping Hands connects people who need support with charities ready to help.")}</p>
        <div className="hero-actions">
          <a className="button" href="/register">{tr("Get started")}</a>
          <a className="button button-secondary" href="/how-it-works">{tr("See how it works")}</a>
        </div>
      </section>
      <section className="home-paths" aria-labelledby="home-paths-heading">
        <div className="home-section-heading"><p className="eyebrow">{tr("Choose your next step")}</p><h2 id="home-paths-heading">{tr("Support, coordinated clearly")}</h2><p>{tr("Start with the path that fits you. You can return here at any time.")}</p></div>
        <div className="home-path-grid">
          <article className="home-path-card"><span className="home-path-number">01</span><h3>{tr("Request support for someone")}</h3><p>{tr("Submit an intake on someone’s behalf, then follow it as it moves through review.")}</p><a href="/register/requester">{tr("Create a requester account")} <span aria-hidden="true">→</span></a></article>
          <article className="home-path-card"><span className="home-path-number">02</span><h3>{tr("Coordinate assistance")}</h3><p>{tr("Review requests, match needs with services, and follow up on reported outcomes.")}</p><a href="/login">{tr("Sign in to your workspace")} <span aria-hidden="true">→</span></a></article>
          <article className="home-path-card"><span className="home-path-number">03</span><h3>{tr("Partner as a charity")}</h3><p>{tr("Submit an application, manage service capacity, and report on assigned referrals.")}</p><a href="/register/charity">{tr("Register your charity")} <span aria-hidden="true">→</span></a></article>
        </div>
      </section>
    </main>
  );
}

function HowItWorksPage() {
  return (
    <main className="page">
      <header className="topbar">
        <BrandLink />
        <PublicNav />
      </header>
      <section className="content">
        <p className="eyebrow">{tr("A clear path to support")}</p>
        <h1>{tr("How it works")}</h1>
        <p>{tr("A person makes a request and a coordinator helps connect it with an approved charity.")}</p>
        <ol className="process-steps">
          <li><span>01</span><div><h2>{tr("Describe the need")}</h2><p>{tr("A beneficiary submits a request and can review its progress.")}</p></div></li>
          <li><span>02</span><div><h2>{tr("Review and match")}</h2><p>{tr("A coordinator reviews each need and connects it with a suitable charity service.")}</p></div></li>
          <li><span>03</span><div><h2>{tr("Follow up")}</h2><p>{tr("The charity reports on assigned work, and the coordinator reviews the outcome and request history.")}</p></div></li>
        </ol>
      </section>
    </main>
  );
}

function HostedWorkflow({ workspace, children }) {
  return <SessionProvider><HostRoleGate workspace={workspace}>{children}</HostRoleGate></SessionProvider>;
}

function App() {
  const path = window.location.pathname.replace(/\/+$/, '') || '/';
  if (path === '/register') return <RegisterPage />;
  const workspace = workspaceFromHostname(window.location.hostname);
  if (workspace) {
    const requiredWorkspace = workspaceForPath(path);
    if (requiredWorkspace && requiredWorkspace !== workspace) {
      return <SessionProvider><WrongHostRoute current={workspace} expected={requiredWorkspace} path={path} /></SessionProvider>;
    }
    if (path === '/') return <SessionProvider><WorkspaceEntryPage workspace={workspace} /></SessionProvider>;
    if (path === '/how-it-works') return <HowItWorksPage />;
    if (path === '/register/beneficiary') return <BeneficiarySignupPage />;
    if (path === '/register/requester') return <ThirdPartyRequesterSignupPage />;
    if (path === '/register/charity') return <CharitySignupPage />;
    if (path === '/login') return <SessionProvider><LoginPage /></SessionProvider>;
    if (path === '/demo') return <HostedWorkflow workspace={workspace}><DemoPage /></HostedWorkflow>;
    if (path === '/coordinator/standards') return <HostedWorkflow workspace={workspace}><CoordinatorStandardsPage /></HostedWorkflow>;
    if (path === '/charity/application') return <HostedWorkflow workspace={workspace}><CharityApplicationPage /></HostedWorkflow>;
    if (path === '/coordinator/applications') return <HostedWorkflow workspace={workspace}><CoordinatorApplicationsPage /></HostedWorkflow>;
    if (path === '/coordinator/requests') return <HostedWorkflow workspace={workspace}><CoordinatorRequestReviewPage /></HostedWorkflow>;
    if (path === '/coordinator/follow-up') return <HostedWorkflow workspace={workspace}><CoordinatorFollowUpClosurePage /></HostedWorkflow>;
    if (path === '/coordinator/matching') return <HostedWorkflow workspace={workspace}><CoordinatorMatchingPage /></HostedWorkflow>;
    if (path === '/requests/new') return <HostedWorkflow workspace={workspace}><BeneficiaryRequestPage /></HostedWorkflow>;
    if (path === '/requests/progress') return <HostedWorkflow workspace={workspace}><BeneficiaryRequestProgressPage /></HostedWorkflow>;
    if (path === '/requester/intakes/new') return <HostedWorkflow workspace={workspace}><ThirdPartyRequesterGate><RequesterIntakePage /></ThirdPartyRequesterGate></HostedWorkflow>;
    if (path === '/requester/requests') return <HostedWorkflow workspace={workspace}><ThirdPartyRequesterGate><RequesterRequestsPage /></ThirdPartyRequesterGate></HostedWorkflow>;
    if (path === '/charity/referrals') return <HostedWorkflow workspace={workspace}><CharityReferralPage /></HostedWorkflow>;
    if (path === '/charity/services') return <HostedWorkflow workspace={workspace}><CharityServicesPage /></HostedWorkflow>;
    return <SessionProvider><WorkspaceEntryPage workspace={workspace} /></SessionProvider>;
  }
  if (path === '/how-it-works') return <HowItWorksPage />;
  if (path === '/demo') return <SessionProvider><DemoPage /></SessionProvider>;
  if (path === '/register/beneficiary') return <BeneficiarySignupPage />;
  if (path === '/register/requester') return <ThirdPartyRequesterSignupPage />;
  if (path === '/register/charity') return <CharitySignupPage />;
  if (path === '/login') return <SessionProvider><LoginPage /></SessionProvider>;
  if (path === '/coordinator/standards') return <SessionProvider><CoordinatorStandardsPage /></SessionProvider>;
  if (path === '/charity/application') return <SessionProvider><CharityApplicationPage /></SessionProvider>;
  if (path === '/coordinator/applications') return <SessionProvider><CoordinatorApplicationsPage /></SessionProvider>;
  if (path === '/coordinator/requests') return <SessionProvider><CoordinatorRequestReviewPage /></SessionProvider>;
  if (path === '/coordinator/follow-up') return <SessionProvider><CoordinatorFollowUpClosurePage /></SessionProvider>;
  if (path === '/coordinator/matching') return <SessionProvider><CoordinatorMatchingPage /></SessionProvider>;
  if (path === '/requests/new') return <SessionProvider><BeneficiaryRequestPage /></SessionProvider>;
  if (path === '/requests/progress') return <SessionProvider><BeneficiaryRequestProgressPage /></SessionProvider>;
  if (path === '/requester/intakes/new') return <HostedWorkflow workspace="requester"><ThirdPartyRequesterGate><RequesterIntakePage /></ThirdPartyRequesterGate></HostedWorkflow>;
  if (path === '/requester/requests') return <HostedWorkflow workspace="requester"><ThirdPartyRequesterGate><RequesterRequestsPage /></ThirdPartyRequesterGate></HostedWorkflow>;
  if (path === '/charity/referrals') return <SessionProvider><CharityReferralPage /></SessionProvider>;
  if (path === '/charity/services') return <SessionProvider><CharityServicesPage /></SessionProvider>;
  return <HomePage />;
}

createRoot(document.getElementById('root')).render(<App />);
