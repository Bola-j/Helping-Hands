import './auth.css';
import { PublicNav } from './PublicNav';

const ASIDE = {
  register: { title: 'Create your account', intro: 'Which kind of account do you need?' },
  beneficiary: { title: 'Get support', intro: 'Create an account to send requests for help.' },
  charity: { title: 'Register your charity', intro: 'Tell us about your organization. We review every application.' },
  login: { title: 'Sign in', intro: 'Enter your email and password.' },
};

export function AuthShell({ active, children }) {
  const aside = ASIDE[active];
  const signingUp = active === 'beneficiary' || active === 'charity';

  return (
    <div className="auth-page">
      <header className="auth-topbar">
        <a className="auth-brand" href="/" aria-label="Helping Hands home">Helping Hands</a>
        <PublicNav active={active === 'login' ? 'login' : 'register'} />
      </header>
      <main className="auth-main auth-main-single">
        <section className="auth-aside">
          <h1>{aside.title}</h1>
          <p>{aside.intro}</p>
          {signingUp && <a href="/register">Choose a different account type</a>}
        </section>
        <section className="auth-card">
          <div className="auth-card-body">{children}</div>
        </section>
      </main>
    </div>
  );
}