import { AuthShell } from './AuthShell';
import { Field, FormAlert, PasswordField, SubmitButton } from './fields';
import { ReferenceSlip } from './ReferenceSlip';
import { useSignupForm } from './useSignupForm';
import { PASSWORD_MIN, required, validEmail, validPassword, validPasswordConfirmation } from './validation';
import { registerCharity } from '../session/registerCharity';

import { tr, trAttribute } from '../i18n/translate.js';
const INITIAL = {
  representativeDisplayName: '', email: '', password: '', confirmPassword: '',
  organizationName: '', contactDetails: '', registrationInformation: '',
};

function validate(values) {
  return {
    representativeDisplayName: required(values.representativeDisplayName, 'Enter your name.'),
    email: validEmail(values.email),
    password: validPassword(values.password),
    confirmPassword: validPasswordConfirmation(values.password, values.confirmPassword),
    organizationName: required(values.organizationName, 'Enter the name of your organization.'),
    contactDetails: validEmail(values.contactDetails),
  };
}

function submit(values) {
  return registerCharity({
    representativeDisplayName: values.representativeDisplayName.trim(),
    email: values.email.trim(),
    password: values.password,
    organizationName: values.organizationName.trim(),
    contactDetails: values.contactDetails.trim(),
    registrationInformation: values.registrationInformation,
  });
}

export function CharitySignupPage() {
  const { values, errors, formError, busy, result, setValue, onSubmit } =
    useSignupForm({ initial: INITIAL, validate, submit });

  return (
    <AuthShell active="charity">
      {result ? (
        <ReferenceSlip
          tone="pending"
          heading="Application received"
          reference={result.reference}
          status="Pending review"
          action={<a className="auth-button" href="/login">{tr("Sign in")}</a>}
        >
          <p>{tr("A coordinator has to approve this application. Your charity stays inactive until then.")}</p>
          <p>{tr("Creating this account did not sign you in.")}</p>
        </ReferenceSlip>
      ) : (
        <form onSubmit={onSubmit} noValidate>
          <h2>{tr("Representative and organization")}</h2>
          <FormAlert>{tr(formError)}</FormAlert>
          <Field id="representativeDisplayName" label={trAttribute("label", "Your name")} autoComplete="name"
            value={values.representativeDisplayName} error={errors.representativeDisplayName}
            onChange={v => setValue('representativeDisplayName', v)} />
          <Field id="email" type="email" label={trAttribute("label", "Email")} autoComplete="email" required
            value={values.email} error={errors.email} onChange={v => setValue('email', v)} />
          <PasswordField id="password" label={trAttribute("label", "Password")} autoComplete="new-password"
            hint={`At least ${PASSWORD_MIN} characters.`}
            value={values.password} error={errors.password} onChange={v => setValue('password', v)} />
          <PasswordField id="confirmPassword" label={trAttribute("label", "Confirm password")} autoComplete="new-password"
            required showLength={false}
            value={values.confirmPassword} error={errors.confirmPassword} onChange={v => setValue('confirmPassword', v)} />
          <Field id="organizationName" label={trAttribute("label", "Organization name")} autoComplete="organization"
            value={values.organizationName} error={errors.organizationName}
            onChange={v => setValue('organizationName', v)} />
          <Field id="contactDetails" type="email" label={trAttribute("label", "Organization contact email")} autoComplete="email" required
            hint={trAttribute("hint", "Use an email address where a coordinator can reach the organization.")}
            value={values.contactDetails} error={errors.contactDetails}
            onChange={v => setValue('contactDetails', v)} />
          <Field id="registrationInformation" label={trAttribute("label", "Registration information")} optional multiline
            hint={trAttribute("hint", "A charity registration number or other details that help a coordinator review the application.")}
            value={values.registrationInformation} error={errors.registrationInformation}
            onChange={v => setValue('registrationInformation', v)} />
          <SubmitButton busy={busy} label={trAttribute("label", "Submit application")} busyLabel={trAttribute("busyLabel", "Submitting application…")} />
        </form>
      )}
    </AuthShell>
  );
}
