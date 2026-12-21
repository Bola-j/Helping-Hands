import { useState } from 'react';
import { AuthShell } from './AuthShell';
import { Field, FormAlert, PasswordField, SubmitButton } from './fields';
import { ApiError } from '../session/ApiError';
import { authErrorMessage } from '../session/authErrorMessage';
import { registerThirdPartyRequester } from '../session/registerThirdPartyRequester';
import { useRequesterLanguage } from '../requester/useRequesterLanguage';
import { tr } from '../i18n/translate.js';
import { PASSWORD_HINT, validPassword } from './validation';
import { readServerFieldErrors } from './serverErrors';

const TEXT = {
  en: {
    title: 'Request support for someone',
    intro: 'Create an account to submit and follow requests on behalf of a beneficiary.',
    name: 'Your name', email: 'Email', password: 'Password', confirm: 'Confirm password',
    confirmError: 'Confirm your password.', mismatch: 'Passwords do not match.',
    create: 'Create requester account', creating: 'Creating account…',
    created: 'Requester account created',
    createdText: 'Your account is ready. Registration did not sign you in. Use the sign-in button to continue to the requester workspace.',
    signIn: 'Sign in to requester workspace', nameError: 'Enter your name.',
    emailError: 'Enter a valid email address.', formError: 'Check the highlighted fields and try again.',
  },
  ar: {
    title: 'طلب المساعدة لشخص آخر',
    intro: 'أنشئ حساباً لإرسال الطلبات ومتابعتها نيابةً عن المستفيد.',
    name: 'اسمك', email: 'البريد الإلكتروني', password: 'كلمة المرور', confirm: 'تأكيد كلمة المرور',
    confirmError: 'أكّد كلمة المرور.', mismatch: 'كلمتا المرور غير متطابقتين.',
    create: 'إنشاء حساب مقدّم طلب', creating: 'جارٍ إنشاء الحساب…',
    created: 'تم إنشاء حساب مقدّم الطلب',
    createdText: 'حسابك جاهز. لم يتم تسجيل الدخول تلقائياً. استخدم زر تسجيل الدخول للمتابعة إلى مساحة مقدّم الطلب.',
    signIn: 'تسجيل الدخول إلى مساحة مقدّم الطلب', nameError: 'أدخل اسمك.',
    emailError: 'أدخل بريداً إلكترونياً صحيحاً.', formError: 'راجع الحقول المحددة ثم حاول مرة أخرى.',
  },
};

const emailIsValid = value => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim());

export function ThirdPartyRequesterSignupPage() {
  const [locale, setLocale] = useRequesterLanguage();
  const t = TEXT[locale];
  const [values, setValues] = useState({ displayName: '', email: '', password: '', confirmPassword: '' });
  const [errors, setErrors] = useState({});
  const [formError, setFormError] = useState('');
  const [busy, setBusy] = useState(false);
  const [created, setCreated] = useState(null);

  function setValue(name, value) {
    setValues(current => ({ ...current, [name]: value }));
    setErrors(current => ({ ...current, [name]: '', ...(name === 'password' && { confirmPassword: '' }) }));
  }

  async function onSubmit(event) {
    event.preventDefault();
    const form = event.currentTarget;
    const found = {
      displayName: values.displayName.trim() ? '' : t.nameError,
      email: emailIsValid(values.email) ? '' : t.emailError,
      password: validPassword(values.password),
      confirmPassword: !values.confirmPassword ? t.confirmError
        : values.confirmPassword !== values.password ? t.mismatch : '',
    };
    setErrors(found);
    setFormError('');
    if (Object.values(found).some(Boolean)) {
      setFormError(t.formError);
      requestAnimationFrame(() => form.querySelector('[aria-invalid="true"]')?.focus());
      return;
    }
    setBusy(true);
    try {
      const result = await registerThirdPartyRequester(values);
      setCreated(result);
      setValues({ displayName: '', email: '', password: '', confirmPassword: '' });
    } catch (error) {
      if (error instanceof ApiError && error.kind === 'invalid') {
        const fields = await readServerFieldErrors(error);
        setErrors(fields);
        if (fields.password || fields.registration) {
          setFormError(fields.password || fields.registration);
          requestAnimationFrame(() => form.querySelector('[aria-invalid="true"]')?.focus());
          return;
        }
      }
      setFormError(error instanceof ApiError && error.kind === 'conflict'
        ? (locale === 'ar' ? 'قد يكون هناك حساب بهذا البريد الإلكتروني. سجّل الدخول أو استخدم بريداً آخر.' : 'An account with this email may already exist. Sign in or use a different email.')
        : locale === 'ar' && error instanceof ApiError
          ? (error.kind === 'network' || error.kind === 'unavailable' ? 'الخدمة غير متاحة. تحقق من تشغيل الخدمات ثم حاول مرة أخرى.' : error.kind === 'invalid' ? 'راجع البيانات وأعد المحاولة.' : 'تعذر إنشاء الحساب الآن. حاول مرة أخرى.')
          : authErrorMessage(error, 'signup'));
    } finally { setBusy(false); }
  }

  return <AuthShell active="requester" locale={locale} onLocaleChange={setLocale}>
    <div className="requester-auth-content">
      {created ? <section className="auth-slip auth-slip-ready" aria-labelledby="requester-signup-success">
        <h2 id="requester-signup-success" tabIndex={-1}>{t.created}</h2>
        <p>{t.createdText}</p>
        <a className="auth-button" href="/login">{t.signIn}</a>
      </section> : <form onSubmit={onSubmit} noValidate>
        <h2>{t.title}</h2>
        <FormAlert>{tr(formError)}</FormAlert>
        <Field id="displayName" label={t.name} autoComplete="name" value={values.displayName} error={errors.displayName} onChange={value => setValue('displayName', value)} />
        <Field id="email" type="email" label={t.email} autoComplete="email" value={values.email} error={errors.email} onChange={value => setValue('email', value)} />
        <PasswordField id="password" label={t.password} hint={PASSWORD_HINT} autoComplete="new-password" value={values.password} error={errors.password} onChange={value => setValue('password', value)} />
        <PasswordField id="confirmPassword" label={t.confirm} autoComplete="new-password" required showLength={false} value={values.confirmPassword} error={errors.confirmPassword} onChange={value => setValue('confirmPassword', value)} />
        <SubmitButton busy={busy} label={t.create} busyLabel={t.creating} />
      </form>}
    </div>
  </AuthShell>;
}
