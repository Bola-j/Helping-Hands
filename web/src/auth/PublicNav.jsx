import './public-nav.css';
import { workspaceFromHostname } from '../navigation/workspaces';
import { getLocale } from '../i18n/translate.js';
import { tr, trAttribute } from '../i18n/translate.js';
import { LanguageControl } from '../i18n/LanguageControl.jsx';
export function PublicNav({ active, locale }) {
  locale ??= getLocale();
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  return (
    <nav aria-label={trAttribute("aria-label", "Main navigation")} className="public-nav">
      <a href="/how-it-works">{tr('How it works')}</a>
      <a className="nav-button" href="/login" aria-current={active === 'login' ? 'page' : undefined}>{tr('Sign in')}</a>
      {workspace !== 'admin' && (
        <a className="nav-button nav-button-primary" href="/register" aria-current={active === 'register' ? 'page' : undefined}>{tr('Register')}</a>
      )}
      <LanguageControl />
    </nav>
  );
}
