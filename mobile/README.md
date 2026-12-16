# Helping Hands mobile app

Beneficiary-only Flutter app for Android and iOS. The app communicates with the existing API through Dio; it must not connect directly to PostgreSQL.

## Run locally

From this directory:

```sh
flutter pub get
flutter run
```

## Brand identity

The approved Helping Hands identity is defined in
[`../docs/references/helping-hands-brand-kit/brand-identity.md`](../docs/references/helping-hands-brand-kit/brand-identity.md).
Flutter colors and typography are centralized in `lib/core/theme/`; the
approved mark is in `assets/brand/`. Manrope and DM Sans use their OFL notices;
Noto Sans Arabic remains the Arabic fallback. Source and license attribution is
recorded in [`docs/brand-asset-attribution.md`](docs/brand-asset-attribution.md).

Configure the API base URL for the target environment:

```sh
flutter run --dart-define=API_BASE_URL=https://your-api-host
```

The session data layer follows the API's cookie and antiforgery contract. It uses an in-memory cookie jar shared by Dio requests; cookies are cleared by the API's logout response and are not persisted across app restarts. Passwords are passed to the sign-in request only and are not stored. The API base URL defaults to `https://localhost:8443` (the Docker Compose API's default port) and can be overridden with `--dart-define=API_BASE_URL=...`; the isolated demo stack in `docs/phase-1-demo-guide.md` uses `https://localhost:18443`. For an Android emulator, run `adb reverse tcp:<port> tcp:<port>` for that same port. In debug builds, failed API calls print `API FAIL: <type> | <method> <url> | status=...` to the console. Native TLS verification remains enabled. Dart's HTTP client does not use the Android or iOS user certificate store, so for a local self-signed API certificate in a debug run, pass `--dart-define=API_CERTIFICATE_BASE64=<base64 of the PEM certificate>`; it adds that certificate as an extra trust anchor, is ignored in release builds, and does not disable verification. Do not add certificate bypasses.

The session repository supports beneficiary registration, sign-in, current-user lookup, and sign-out. Registration and sign-in are separate. The repository distinguishes invalid sign-in credentials (401 on login), an expired session (401 after this process has authenticated), no current session (401 before authentication), denied (403), invalid request (400), and API unavailable (connection failures and 5xx). The session can only be retained during the running process; it is not restored across app restarts.

See [`docs/native-session-spike.md`](docs/native-session-spike.md) for implemented coverage and live API limitations before starting dependent auth or request screens.

## Beneficiary account creation

The Create Account screen submits the backend contract fields to
`POST /api/v1/auth/register/beneficiary`: `displayName`, `email`, `password`,
optional `contactDetails`, and `isFamily`. It retrieves and sends the API's
antiforgery token and cookie through Dio. Registration is separate from sign-in
and displays the account's beneficiary reference after a successful response.
The app never connects directly to PostgreSQL.

The native registration integration test is
`integration_test/beneficiary_registration_api_test.dart`. It writes a fictional
beneficiary to the configured API, so run it only against an isolated disposable
database and API with a test certificate trusted explicitly by the test client.
TLS verification remains enabled.

The request-list integration test is
`integration_test/beneficiary_requests_api_test.dart`. It registers a fictional
beneficiary, verifies the empty list, submits a fictional single-need request,
and verifies the returned request through the same authenticated Dio client.
Run it only against an isolated disposable API/database; configure
`API_BASE_URL` and `API_CERTIFICATE_BASE64` with a trusted test endpoint.

## Phase 1 demo

See [`docs/phase-1-demo-guide.md`](docs/phase-1-demo-guide.md) for isolated API setup, Android/iOS launch instructions, the fictional beneficiary walkthrough, and course evidence checklist.

## Verify

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter build apk --debug
# macOS with Xcode:
flutter build ios --no-codesign
```

GitHub Actions runs the formatting, analysis, unit/widget test, and Android APK
checks on pushes and pull requests. An unsigned iOS build runs on a GitHub-hosted
macOS runner. The `integration_test/` cases write fictional accounts and requests;
run them only against an isolated disposable API/database with the test certificate
explicitly trusted, never against a shared or production service.

See the [Phase 2 build and release guide](docs/phase-2-release-guide.md) for
build evidence, isolated smoke rehearsals, signing requirements and distribution
decisions.

## Structure

- `lib/app/`: app setup, route table, and app-wide dependency providers.
- `lib/core/`: shared theme, Dio configuration, and button, text-field, and card components. Buttons expose loading/disabled states, fields expose error/disabled states, and cards expose selection.
- `lib/features/welcome/`: welcome feature; `application/` contains its locale Cubit and `presentation/` its UI.
- `lib/features/auth/`: beneficiary registration DTOs, API data source, repository, BLoC and Create Account screen, alongside the session contract and API repository.
- `lib/features/requests/`: typed request summaries, cursor-aware API repository/BLoC, Home and My Requests screens, and API-state rendering.
- `lib/l10n/`: English and Arabic strings; Arabic uses RTL through Flutter localization.
- `assets/brand/`, `assets/icons/`, and `assets/fonts/`: approved Helping Hands brand assets, reusable interface icons, Manrope/DM Sans/Noto Sans Arabic fonts, and their license notices.

The Welcome & Language, beneficiary Create Account, Sign In, Session Expired, Home, My Requests List, and Profile/Sign Out flows are implemented. Sign-in verifies the current user has the Beneficiary role before opening Home. Home and My Requests call `GET /api/v1/requests`; the API applies beneficiary authorization and returns an array plus optional `X-Next-Cursor`. The client requests 25 per page and distinguishes successful empty results from expired, denied, unavailable, and unexpected outcomes. Request status labels do not imply that aid was delivered. The API must be reachable over trusted HTTPS from the selected Android/iOS device. Never disable TLS verification or put credentials in source.

The Phase 1 single-need entry point on Home remains for the separate single-need issue; the Phase 2 multi-need action is disabled in this Phase 1 client.
