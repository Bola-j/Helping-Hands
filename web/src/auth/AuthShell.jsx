import './auth.css';
import { PublicNav } from './PublicNav';
import { WORKSPACES, workspaceFromHostname } from '../navigation/workspaces';

import { tr, trAttribute } from '../i18n/translate.js';
import { getLocale } from '../i18n/translate.js';
import { BrandLink } from '../BrandLink.jsx';
const ASIDE = {
  register: { title: 'Create your account', intro: 'Which kind of account do you need?' },
  beneficiary: { title: 'Get support', intro: 'Create an account to send requests for help.' },
  requester: { title: 'Request support for someone', intro: 'Create a requester account to submit an intake on behalf of a beneficiary and follow its progress.' },
  charity: { title: 'Register your charity', intro: 'Tell us about your organization. We review every application.' },
  login: { title: 'Sign in', intro: 'Enter your email and password.' },
};

export function AuthShell({ active, children, locale, onLocaleChange }) {
  locale ??= getLocale();
  const aside = ASIDE[active];
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  const signingUp = active === 'beneficiary' || active === 'requester' || active === 'charity';

  return (
    <div className="auth-page" lang={locale} dir={locale === 'ar' ? 'rtl' : 'ltr'}>
      <header className="auth-topbar">
        <BrandLink className="auth-brand" />
        <div className="auth-topbar-actions">
          <PublicNav active={active === 'login' ? 'login' : 'register'} locale={locale} />
        </div>
      </header>
      <main className="auth-main auth-main-single">
        <section className="auth-aside">
          {workspace && <p className="auth-host-context">{tr(WORKSPACES[workspace].label)} {tr("workspace")}</p>}
          <h1>{tr(aside.title)}</h1>
          <p>{tr(aside.intro)}</p>
          {signingUp && <a href="/register">{tr('Choose a different account type')}</a>}
        </section>
        <section className="auth-card">
          <div className="auth-card-body">{children}</div>
        </section>
      </main>
    </div>
  );
}
