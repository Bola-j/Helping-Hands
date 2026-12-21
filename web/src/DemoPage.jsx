import { useState } from 'react';
import { useBeneficiaryDemo } from './session/useBeneficiaryDemo';
import { BrandLink } from './BrandLink.jsx';
import { LanguageControl } from './i18n/LanguageControl.jsx';

import { PASSWORD_MIN, validPassword, validPasswordConfirmation } from './auth/validation.js';
import { tr, trAttribute } from './i18n/translate.js';
export function DemoPage() {
  const demo = useBeneficiaryDemo();
  const [mode, setMode] = useState('register');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [passwordError, setPasswordError] = useState('');
  const [confirmError, setConfirmError] = useState('');
  const [description, setDescription] = useState('');
  const [authorityConfirmed, setAuthorityConfirmed] = useState(false);
  const [sharingAgreed, setSharingAgreed] = useState(false);
  const status = demo.session.status;
  const isBeneficiary = status === 'authenticated' && demo.session.user.roles.includes('Beneficiary');
  const canSubmitRequest = description.trim().length >= 10 && authorityConfirmed && sharingAgreed;

  function submitAuth(event) {
    event.preventDefault();
    if (mode === 'register') {
      const tooShort = validPassword(password);
      const mismatch = validPasswordConfirmation(password, confirmPassword);
      setPasswordError(tooShort);
      setConfirmError(mismatch);
      if (tooShort || mismatch) return;
      demo.register(name.trim(), email.trim(), password).then(created => { if (created) { setConfirmPassword(''); setMode('login'); } });
    } else {
      demo.login(email.trim(), password);
    }
  }

  function submitRequest(event) {
    event.preventDefault();
    if (!canSubmitRequest) return;
    demo.submitRequest(description.trim()).then(saved => {
      if (saved) {
        setDescription('');
        setAuthorityConfirmed(false);
        setSharingAgreed(false);
      }
    });
  }

  return (
    <main className="page">
      <header className="topbar">
        <BrandLink />
        <nav aria-label={trAttribute("aria-label", "Main navigation")}><a href="/how-it-works">{tr("How it works")}</a><LanguageControl /></nav>
      </header>
      <section className="content">
        <p className="eyebrow">{tr("Fictional data demo")}</p>
        <h1>{tr("Beneficiary request demo")}</h1>
        <p>{tr("Create a demo account, sign in, submit one request for a single need, and see its reference and status.")}</p>

        {demo.error && <p role="alert" className="demo-error">{tr(demo.error)}</p>}
        {demo.notice && <p role="status" className="demo-notice">{tr(demo.notice)}</p>}
        {status === 'loading' && <p>{tr("Checking your session…")}</p>}
        {status === 'unavailable' && <p className="demo-error">{tr("The session service is unavailable. Check that the API is running, then reload this page.")}</p>}

        {status === 'anonymous' && (
          <form className="demo-card" onSubmit={submitAuth}>
            <div className="demo-modes">
              <button type="button" aria-pressed={mode === 'register'} onClick={() => setMode('register')}>{tr("Create account")}</button>
              <button type="button" aria-pressed={mode === 'login'} onClick={() => setMode('login')}>{tr("Sign in")}</button>
            </div>
            {mode === 'register' && (
              <label>{tr("Display name")}<input value={name} onChange={e => setName(e.target.value)} autoComplete="name" required /></label>
            )}
            <label>{tr("Email")}<input type="email" value={email} onChange={e => setEmail(e.target.value)} autoComplete="email" required /></label>
            <label>{tr("Password")}<input type="password" value={password} onChange={e => { setPassword(e.target.value); setPasswordError(''); setConfirmError(''); }} autoComplete={mode === 'register' ? 'new-password' : 'current-password'} aria-invalid={mode === 'register' && passwordError ? 'true' : undefined} aria-describedby={mode === 'register' ? 'demo-password-hint' : undefined} required /></label>
            {mode === 'register' && (
              <>
                <small id="demo-password-hint">{tr(`At least ${PASSWORD_MIN} characters.`)}</small>
                {passwordError && <p role="alert" className="demo-error">{tr(passwordError)}</p>}
                <label>{tr("Confirm password")}<input type="password" value={confirmPassword} onChange={e => { setConfirmPassword(e.target.value); setConfirmError(''); }} autoComplete="new-password" aria-invalid={confirmError ? 'true' : undefined} aria-describedby={confirmError ? 'demo-confirm-error' : undefined} required /></label>
                {confirmError && <p id="demo-confirm-error" role="alert" className="demo-error">{tr(confirmError)}</p>}
              </>
            )}
            <button type="submit" disabled={demo.busy}>{mode === 'register' ? tr("Create beneficiary account") : tr("Sign in")}</button>
            <small>{tr("Use fictional details. Registration and sign-in are separate steps.")}</small>
          </form>
        )}

        {status === 'authenticated' && !isBeneficiary && (
          <div className="demo-card">
            <h2>{tr("This demo is for beneficiary accounts")}</h2>
            <p>{tr("Sign out and use a fictional beneficiary account to continue.")}</p>
            <button type="button" onClick={demo.logout} disabled={demo.busy}>{tr("Sign out")}</button>
          </div>
        )}

        {isBeneficiary && (
          <div className="demo-card">
            <h2>{tr("Welcome,")} {demo.session.user.displayName}</h2>
            <p>{tr("Beneficiary reference:")} {demo.profile?.reference ?? 'Loading…'}</p>
            <button type="button" onClick={demo.logout} disabled={demo.busy}>{tr("Sign out")}</button>

            <form onSubmit={submitRequest}>
              <h3>{tr("Submit a single-need request")}</h3>
              <label>{tr("Describe the one need")}
                <textarea value={description} onChange={e => setDescription(e.target.value)} rows={4} placeholder={trAttribute("placeholder", "Describe the support needed (at least 10 characters)")} />
              </label>
              <label className="demo-check">
                <input type="checkbox" checked={authorityConfirmed} onChange={e => setAuthorityConfirmed(e.target.checked)} />
                {tr("I am authorized to make this request.")}
              </label>
              <label className="demo-check">
                <input type="checkbox" checked={sharingAgreed} onChange={e => setSharingAgreed(e.target.checked)} />
                {tr("I agree that these details can be shared with relevant support organizations.")}
              </label>
              <button type="submit" disabled={!canSubmitRequest || demo.busy}>{tr("Submit request")}</button>
            </form>

            <h3>{tr("Your requests")}</h3>
            {demo.requests.length === 0 ? <p>{tr("No requests yet.")}</p> : (
              <ul className="demo-list">
                {demo.requests.map(r => (
                  <li key={r.id}><strong>{r.reference}</strong> — {r.status}<br />{r.description}</li>
                ))}
              </ul>
            )}
            <small>{tr("One need per request. Multi-need requests and charity or coordinator workflows are outside this demo.")}</small>
          </div>
        )}
      </section>
    </main>
  );
}
