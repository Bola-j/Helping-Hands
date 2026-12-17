import './auth.css';
import { PublicNav } from './PublicNav';
import { WORKSPACES, workspaceFromHostname } from '../navigation/workspaces';

const ASIDE = {
  register: { title: 'Create your account', intro: 'Which kind of account do you need?' },
  beneficiary: { title: 'Get support', intro: 'Create an account to send requests for help.' },
  requester: { title: 'Request support for someone', intro: 'Create a requester account to submit an intake on behalf of a beneficiary and follow its progress.' },
  charity: { title: 'Register your charity', intro: 'Tell us about your organization. We review every application.' },
  login: { title: 'Sign in', intro: 'Enter your email and password.' },
};

export function AuthShell({ active, children, locale = 'en', onLocaleChange }) {
  const aside = locale === 'ar' && active === 'requester'
    ? { title: 'طلب المساعدة لشخص آخر', intro: 'أنشئ حساباً لإرسال طلب نيابةً عن مستفيد ومتابعة تقدمه.' }
    : ASIDE[active];
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  const signingUp = active === 'beneficiary' || active === 'requester' || active === 'charity';

  return (
    <div className="auth-page" lang={locale} dir={locale === 'ar' ? 'rtl' : 'ltr'}>
      <header className="auth-topbar">
        <a className="auth-brand" href="/" aria-label="Helping Hands home">Helping Hands</a>
        <div className="auth-topbar-actions">
          <PublicNav active={active === 'login' ? 'login' : 'register'} locale={locale} />
          {onLocaleChange && <button type="button" className="auth-language-toggle" aria-label={locale === 'ar' ? 'Change language to English' : 'Change language to Arabic'} onClick={() => onLocaleChange(locale === 'ar' ? 'en' : 'ar')}>{locale === 'ar' ? 'English' : 'العربية'}</button>}
        </div>
      </header>
      <main className="auth-main auth-main-single">
        <section className="auth-aside">
          {workspace && <p className="auth-host-context">{WORKSPACES[workspace].label} workspace</p>}
          <h1>{aside.title}</h1>
          <p>{aside.intro}</p>
          {signingUp && <a href="/register">{locale === 'ar' ? 'اختيار نوع حساب آخر' : 'Choose a different account type'}</a>}
        </section>
        <section className="auth-card">
          <div className="auth-card-body">{children}</div>
        </section>
      </main>
    </div>
  );
}
