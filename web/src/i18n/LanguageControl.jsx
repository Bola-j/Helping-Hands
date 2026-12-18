import { getLocale, setLocale } from './translate.js';
import { tr } from './translate.js';

export function LanguageControl() {
  const locale = getLocale();
  const nextLocale = locale === 'ar' ? 'en' : 'ar';
  return (
    <button
      type="button"
      className="language-switch"
      lang={nextLocale}
      aria-label={tr(locale === 'ar' ? 'Change language to English' : 'Change language to Arabic')}
      onClick={() => setLocale(nextLocale)}
    >
      {locale === 'ar' ? 'English' : 'العربية'}
    </button>
  );
}
