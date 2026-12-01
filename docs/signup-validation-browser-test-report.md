# Signup and Sign-in Browser Test Report

**Run date:** 1 December 2026  
**Environment:** Local Helping Hands browser app at `https://localhost:8444`, backed by the local Docker API and fictional PostgreSQL data. The web image was rebuilt before this repeat pass and the browser cache was force-refreshed.  
**Scope:** Beneficiary and charity self-registration, sign-in validation, returned server validation, and reciprocal role-gated page access. This report records observed browser outcomes; it is not production or coordinator/admin account certification.

## Passed cases

| ID | Scenario | Observed result |
| --- | --- | --- |
| B-01 | Submit beneficiary signup with all required fields empty. | Inline required-field messages appeared; no request was submitted. |
| B-02 | Submit beneficiary signup with malformed email and a password shorter than eight characters. | Email and password errors appeared inline; submission was blocked. |
| B-03 | Submit beneficiary signup with valid details and optional free-form contact details. | Account and profile were created; reference `BEN-00000002` appeared; the page stated signup did not sign the user in. |
| B-04 | Submit a valid-length password that violates the server password policy. | API password-policy message appeared on the password field; no success state appeared. |
| B-05 | Repeat beneficiary signup with the account email already registered. | API duplicate-email message appeared on the email field; no success state appeared. |
| B-06 | Sign in with malformed email and blank password. | Email and password messages appeared inline; request was blocked. |
| B-07 | Sign in to the beneficiary account with an incorrect password. | Generic credential rejection appeared; the session remained unauthenticated. |
| B-08 | Sign in with the beneficiary account’s correct credentials. | Beneficiary workspace opened and displayed the `Beneficiary` role and beneficiary navigation. |
| B-09 | Open the charity application route while signed in as a beneficiary. | Access was denied with “Your account cannot open this page.” |
| C-01 | Submit charity signup with all required fields empty. | Inline required-field messages appeared for representative, account email, password, organization, and contact email. |
| C-02 | Submit charity signup with malformed representative and organization contact emails and a short password. | Each invalid field showed an inline message; submission was blocked. |
| C-03 | Submit charity signup with valid details and optional registration information. | Account and pending application were created; reference `REC-00000002` appeared; the page stated signup did not sign the user in. |
| C-04 | Repeat charity signup with the account email already registered. | API duplicate-email message appeared on the representative email field; no success state appeared. |
| C-05 | Sign in with malformed email and blank password. | Email and password messages appeared inline; request was blocked. |
| C-06 | Sign in to the charity representative account with an incorrect password. | Generic credential rejection appeared; the session remained unauthenticated. |
| C-07 | Sign in with the charity representative account’s correct credentials. | Charity workspace opened and displayed the `RecipientRepresentative` role. |
| C-08 | Open the charity application while signed in as the representative. | Application details displayed with `Pending` status and no coordinator decision. |
| C-09 | Open the beneficiary request route while signed in as the charity representative. | Access was denied with “Beneficiary access required.” |

## Failed cases

None observed in this repeat browser pass. The duplicate-email and server password-policy feedback that was generic in the earlier browser run displayed field-level messages after the rebuilt page was force-refreshed.

## Not run

- Coordinator and Administrator sign-in: these are seeded roles, not signup flows; their credentials were not used for this browser run.
- Coordinator approval of the pending charity: outside the signup/sign-in and input-validation scenarios retested here.
- Browser testing against a remote or production deployment.

The test email addresses used the reserved `.test` domain. Passwords are intentionally omitted from this report.
