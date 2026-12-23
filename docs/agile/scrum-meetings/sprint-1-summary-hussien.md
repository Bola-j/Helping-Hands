# Sprint 1 summary — Hussien Okely

## Goal and scope

The first mobile increment focused on the beneficiary's basic journey. A person should be able to create an account, sign in, submit one need and find the resulting request.

This summary groups the Phase 1 mobile work under Sprint 1 for review. Exact sprint dates and the team's accepted sprint backlog need confirmation from the shared meeting or board records.

## Work completed

### Mobile plan and app foundation

The mobile plan describes the user roles, screens, API dependencies and acceptance criteria. The Flutter project provides Android and iOS targets, navigation, reusable controls, localization and a feature-based structure.

A reviewer can open the app, switch between English and Arabic, and navigate from Welcome to the account screens.

**Evidence** — [Mobile plan](../../mobile-app-scrum-plan.md) and [Flutter foundation](https://github.com/Bola-j/Helping-Hands/commit/7cf3017).

### Secure API session

The app uses Dio to call the shared API. It retains the session cookie in memory and sends the antiforgery token on protected writes. Passwords are not persisted. Registration and sign-in are separate steps.

The session work distinguishes invalid credentials, an expired session, denied access and an unavailable API. Native checks used a disposable API and fictional accounts.

**Evidence** — [Session implementation #139](https://github.com/Bola-j/Helping-Hands/issues/139) ([PR #167](https://github.com/Bola-j/Helping-Hands/pull/167), [commit e55a17f](https://github.com/Bola-j/Helping-Hands/commit/e55a17f)), [Android session check](https://github.com/Bola-j/Helping-Hands/commit/92eba6c) and [native session record](../../../mobile/docs/native-session-spike.md).

### Account creation and sign-in

The Create Account form validates the fields required by the API. After the API confirms registration, the app shows the returned beneficiary reference. The person then signs in using the account credentials.

Sign-in checks the current account before opening the beneficiary home. Sign-out ends the session through the API.

**Evidence** — [Registration](https://github.com/Bola-j/Helping-Hands/commit/b5cca1d), [sign-in](https://github.com/Bola-j/Helping-Hands/commit/eac50b5) and [registration verification](../../../mobile/docs/issue-152-verification.md).

### Home and request submission

Home and My Requests load the signed-in beneficiary's authorized requests. A successful response with no requests has its own empty state. An API failure shows an error and a way to recover.

The single-need form collects a description and requires authority and information-sharing confirmations. The app displays the reference and status only after the API confirms creation. The person can return to My Requests to see the record.

**Evidence** — [Home and list](https://github.com/Bola-j/Helping-Hands/commit/9f35d14), [single-need submission](https://github.com/Bola-j/Helping-Hands/commit/682ff1b).

## Verification and acceptance evidence

The [#156 verification record](../../../mobile/docs/issue-156-verification.md) reports that formatting, analysis, 69 unit/widget tests, an Android debug build and an unsigned iOS build passed at that baseline.

The native API journey passed on Android 16 API 36 and the iPhone 16 Pro Max simulator with iOS 18.6. It registered and signed in a fictional beneficiary, checked an empty list, submitted a need and read the new request. These runs exercised native API calls. Manual screen coverage is recorded separately in the [demo guide](../../../mobile/docs/phase-1-demo-guide.md).

## Challenges and decisions

- **API trust** — A local HTTPS certificate must match the host and be trusted by the device. The native test used an explicit test certificate; verification stayed enabled.
- **Ownership** — The API determines which requests the signed-in beneficiary can see. The app does not accept another person's identifier as proof of access.
- **Uncertain writes** — A timeout can occur after the server receives a request. Check the request list before submitting again.
- **Demo privacy** — Use fictional accounts and requests. Keep passwords, cookies and tokens out of evidence.

## Review and retrospective

Suggested review demonstration

1. Switch language, create a fictional beneficiary and sign in.
2. Show the empty list, submit one need with both confirmations and show the returned reference.
3. Refresh My Requests and show the recorded request.
4. Open the CI and platform evidence and explain its limits.

The next increment adds multi-need intake, progress and history, accessibility improvements and third-party requesting. Actual reviewer feedback and retrospective decisions have not been supplied here. Record them after the team review.
