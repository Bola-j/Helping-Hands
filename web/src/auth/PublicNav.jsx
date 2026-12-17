import './public-nav.css';
import { workspaceFromHostname } from '../navigation/workspaces';

export function PublicNav({ active, locale = 'en' }) {
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  return (
    <nav aria-label="Main navigation" className="public-nav">
      <a href="/how-it-works">{locale === 'ar' ? 'طريقة العمل' : 'How it works'}</a>
      <a className="nav-button" href="/login" aria-current={active === 'login' ? 'page' : undefined}>{locale === 'ar' ? 'تسجيل الدخول' : 'Sign in'}</a>
      {workspace !== 'admin' && (
        <a className="nav-button nav-button-primary" href="/register" aria-current={active === 'register' ? 'page' : undefined}>{locale === 'ar' ? 'إنشاء حساب' : 'Register'}</a>
      )}
    </nav>
  );
}
