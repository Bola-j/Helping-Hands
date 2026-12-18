import { trAttribute } from './i18n/translate.js';

export function BrandLink({ className = 'brand' }) {
  return (
    <a className={`${className} brand-logo-link`} href="/" aria-label={trAttribute('aria-label', 'Helping Hands home')}>
      <img className="brand-logo-mark" src="/helping-hands-mark.png" alt="" width="44" height="44" />
      <span className="brand-logo-wordmark">Helping Hands</span>
    </a>
  );
}
