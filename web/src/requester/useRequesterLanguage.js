import { useState } from 'react';
import { getLocale, persistLocale } from '../i18n/translate.js';

export function useRequesterLanguage() {
  const [locale, setLocale] = useState(() => {
    return getLocale();
  });
  function changeLocale(next) {
    setLocale(next);
    persistLocale(next);
  }
  return [locale, changeLocale];
}
