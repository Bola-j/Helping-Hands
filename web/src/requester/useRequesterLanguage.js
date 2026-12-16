import { useState } from 'react';

const STORAGE_KEY = 'helping-hands-requester-language';

export function useRequesterLanguage() {
  const [locale, setLocale] = useState(() => {
    try { return window.localStorage.getItem(STORAGE_KEY) === 'ar' ? 'ar' : 'en'; }
    catch { return 'en'; }
  });
  function changeLocale(next) {
    setLocale(next);
    try { window.localStorage.setItem(STORAGE_KEY, next); } catch { /* Language still changes for this page. */ }
  }
  return [locale, changeLocale];
}
