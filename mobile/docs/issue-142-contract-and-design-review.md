# Issue #142: Flutter third-party requester contract and design review

## Status

The beneficiary-only Figma export has no dedicated third-party requester frames. The requester journey was therefore designed as a separate role-specific flow using the approved mobile app theme, reusable app components, and verified requester API contracts. These screens are not claimed as pixel-matched Figma frames.

The implementation is based on `main` at `6137bd4` (merged API PR #222). It does not change API, web, database, migration, or Figma files.

## Figma coverage checked

Source file: [Helping Hands mobile UI/UX](https://www.figma.com/design/AR5xFhXpihXlGwUZsZBo3c/SWE_Project_Mobile_UIUX?node-id=0-1).

The 14 saved screen exports were inspected. The represented screens are Welcome & Language; Beneficiary Create Account; Sign In; Session Expired; Beneficiary Home; My Requests; Single-Need Request; Multi-Need Wizard; Confirmations; Submission Progress & Recovery; Submission Confirmation; Request Details & Progress; Request History; and Profile/Language/Sign Out.

| #142 journey stage | What the inspected frames show | Gap for third-party requester |
|---|---|---|
| App entry | Welcome actions create a beneficiary account or sign in | No requester path or role choice |
| Registration | Create Account is labeled for a beneficiary and asks for beneficiary-facing fields | No requester signup screen matching the API's `displayName`, `email`, and `password` contract |
| Sign-in | Shared-looking sign-in frame links to beneficiary account creation | No role-specific requester sign-in and wrong-role guidance |
| Intake | Multi-Need Wizard is a beneficiary catalog request | No case/person intake, prior-help disclosure, or attachment step |
| Confirmation/submission | Generic confirmation, progress/recovery, and submission confirmation frames | They do not specify third-party authority wording, idempotency recovery, or requester receipt presentation |
| Own-request follow-up | Request Details and History are beneficiary frames | No requester-safe approved-organization, report, cleared-evidence, confirmation/dispute presentation |

The Figma MCP inspection could not read the live file during this task because the connected Figma plan reported its call limit. This mapping uses the 14 exported PNGs available locally; confirm whether newer requester frames exist before visual implementation. The exported frames do not authorize inventing the missing screens.

## Verified API contract

Source: merged PR [#222](https://github.com/Bola-j/Helping-Hands/pull/222), [API requester contract](../../docs/third-party-requester-api-status.md), plus the current route handlers and API tests.

| Capability | Contract and verified boundary |
|---|---|
| Registration/session | `POST /api/v1/auth/register/requester` accepts `displayName`, `email`, `password`; registration is separate from sign-in. Existing antiforgery, cookie login, `/auth/me`, and logout routes apply. The session must contain the active `ThirdPartyRequester` role; legacy `Requester` and beneficiary sessions are not accepted by requester operations. |
| Catalog/intake | `GET /api/v1/catalog/current`; `POST /api/v1/requester/intakes` accepts case `displayName`, optional `contactDetails`, `isFamily`, description, both required confirmations, catalog `needs`, and optional prior-help description/quantity/date. It has no client-supplied beneficiary ID. Submit with `Idempotency-Key` (maximum 128 characters). Success returns server `id` and `reference`; same key/payload returns the same receipt; key reuse with a different payload returns 409. |
| Own submissions | `GET /api/v1/requester/requests` pages only the active account's submitted requests (`cursor`, `limit`, `X-Next-Cursor`). `GET /api/v1/requester/requests/{id}/progress` returns the request, recorded needs, prior-help summary/files, eligible reports, explicitly cleared outcome files, requester feedback, and requester-safe action/time history. API authorization requires both the submitter ID and third-party intake ownership. Unrelated records are concealed as 404. |
| Prior-help evidence | `POST /api/v1/requester/intakes/{id}/prior-help-attachments` accepts a single PDF/JPEG/PNG up to 10 MiB and requires a prior-help description. `GET /api/v1/prior-help-attachments/{id}/content` is limited to the submitting requester or coordinator. |
| Outcome evidence/feedback | `GET /api/v1/attachments/{id}/content` allows requester download only when the file is cleared, associated with the requester's own submission, and the helping organization is approved. `POST /api/v1/requester/intakes/{id}/outcomes/{outcomeId}/feedback` accepts `Confirmed` or `Disputed`, a reason for disputes, and the current request version. A dispute can reopen a completed request and block closure until coordinator resolution. |
| Error/recovery | Invalid input 400, expired/unauthenticated 401, denied role 403, missing/unrelated record 404, stale selection/version or idempotency mismatch 409, and service failures. Writes with unknown outcomes must not show success. A manual resubmission of intake must reuse the same key and identical payload; other writes have no documented idempotency guarantee and must not be retried automatically. |

The API uses server authorization; the Flutter role and response checks are defense-in-depth only. Reports and reviews are not independent proof of delivery. Charity and coordinator screens and operations remain web-only.

## Mobile work in this branch

- Added a separate requester session repository that uses the existing cookie/antiforgery data source, registers separately, and rejects any `/auth/me` response without `ThirdPartyRequester`.
- Added typed requester intake, receipt, own-list, progress, report, feedback, history, and attachment models and API/data/repository seams.
- Added requester registration and sign-in, a 3-step person/needs/review intake, mandatory authority and sharing confirmations, confirmed receipt, own-submission list, request progress/history, and participant outcome feedback presentation.
- Added prior-help evidence upload only after server confirmation of the submitted record and when the API projection supports it.
- Added UI states for loading, empty lists, API/session/authorization failures, conflicts, and uncertain intake outcomes. Intake preserves its draft and idempotency key for explicit recovery; the app does not automatically repeat writes.
- Added a distinct requester entry link without changing beneficiary workflows, plus focused API/session/BLoC/widget tests.
- Captured fictional-data iOS Simulator screenshots in `mobile/screenshots/third_party_requester/`.

The UI uses the existing theme palette, typography, cards, button styles, and spacing system. The exported Figma set was reviewed; because no requester-specific frames are present, the requester screen compositions are a new app-native design based on the API workflow, not a Figma pixel-match claim.

## Evidence and next decision

The merged API PR description reports 204 API tests passing against isolated PostgreSQL and authenticated S3-compatible storage, plus an API rehearsal. That is API-owner evidence, not a Flutter live API result; no live API target was used by this mobile work.

The simulator screenshots use an in-memory preview repository with fictional data and demonstrate rendering/navigation only; they do not verify a live API journey or persistence. The API evidence from PR #222 remains API-owner evidence. A live isolated API rehearsal, Android visual/build coverage, and manual assistive-technology verification remain follow-up checks. Keep coordinator review and charity reporting on their web clients.

## Closeout verification — 16 December 2026

Issue #142 remains open. The isolated API and server-side requester lifecycle were exercised. Both Android and iOS now completed requester registration, sign-in, app-driven intake, confirmed receipt, own-submission listing, and progress/history against the live isolated API. Cleared-evidence downloading in the app UI and a live cross-account detail denial are still unverified.

| Criterion | Result | Evidence / limitation |
|---|---|---|
| Requester implementation and API contract | Verified in source | Merged PR [#223](https://github.com/Bola-j/Helping-Hands/pull/223) adds requester-only registration/session, intake, own submissions/progress/history, cleared-evidence handling, and confirmation/dispute. Its contract boundaries are summarized above. |
| Flutter formatting | Verified locally | `dart format --output=none --set-exit-if-changed lib test integration_test` completed; 111 files checked, none changed. |
| Flutter static analysis | Verified locally | `flutter analyze` completed with no issues. |
| Flutter unit/widget tests | Verified locally | The full `flutter test` suite passed: 138 tests. The new weak/strong requester-password widget case confirms invalid input is stopped before registration and API-compatible input proceeds. Tests use isolated fakes and do not establish live persistence. |
| Android build | Verified locally and in CI | The updated Android debug APK built, installed on emulator `emulator-5554`, and launched. The merged PR's [Flutter tests and Android build workflow](https://github.com/Bola-j/Helping-Hands/actions/runs/49660978314/job/152959180552) also passed. |
| iOS build | Verified locally and in CI | The updated unsigned iOS Simulator build succeeded, was installed/launched on iPhone 16 Pro (iOS 18.6), and displayed the corrected password-policy hint. The merged PR's [unsigned iOS build](https://github.com/Bola-j/Helping-Hands/actions/runs/49660978314/job/152959180046) also passed. |
| API automated verification | Verified in CI | The merged PR's [API full verification workflow](https://github.com/Bola-j/Helping-Hands/actions/runs/49660978297/job/152959180297) passed. This is API suite evidence, not a mobile client rehearsal. |
| Isolated live API | Verified | Ran the current API over HTTPS at `https://localhost:28443`, backed by a fresh disposable PostgreSQL database and Moto S3-compatible evidence store. `/health` and `/ready` returned 200 after Docker recovery. This was a local isolated API, not a public/shared/production service. |
| iOS requester account creation and later sign-in | Verified in app | On iPhone 16 Pro (iOS 18.6), the updated Flutter app registered fictional account `qa.ios142.final@example.com`, signed in through the separate requester flow, and loaded its own empty list before submission. The account was persisted in the disposable database. No password is recorded here. |
| iOS requester intake, own list, and progress | Verified in app | The iOS app selected the published fictional grocery standard, collected the case description, required both authority/sharing confirmations, submitted once, and displayed server receipt `REQ-00000004`. The own-submissions list showed that record, and its progress screen rendered the returned status, need, and `Submitted` history event. |
| Android requester registration, sign-in, and live API | Verified in app | On Android emulator `emulator-5554`, the registration UI first received an API 400 because its old client validator accepted a password without the API-required symbol. The backend response identified `PasswordRequiresNonAlphanumeric`; no backend behavior was changed. The client validator and EN/AR hint were aligned to the actual Identity policy (12+ characters, uppercase, lowercase, digit, symbol), a regression test was added, and registration then succeeded. The requester signed in and loaded its own empty list before submitting. |
| Android requester intake, own list, and progress | Verified in app | The Android app selected the published fictional grocery standard, confirmed authority and information sharing, submitted once, and showed receipt `REQ-00000003`. Its own-submissions list showed one record; opening it displayed the returned `Submitted` status, need, and history. |
| API lifecycle and database persistence | Verified against the disposable database | PostgreSQL showed `REQ-00000002`, `REQ-00000003`, and `REQ-00000004` as third-party intakes with one need each and the `ThirdPartyRequester` submitter role. `REQ-00000001` remains the earlier server-driven lifecycle fixture (`Completed`) with outcome and feedback. Coordinator/charity steps for that fixture used APIs, not mobile workflows. |
| Ownership boundary | Partially verified | The iOS account's app list contained its own `REQ-00000004`; the Android account's app list contained its own `REQ-00000003`; neither list displayed the other account's record. The API progress route previously returned the signed-in request, and an unknown ID returned 404. A live request for the other account's known ID was not attempted; authorization code and automated tests enforce submitter ownership. |
| Cleared evidence UI download | Not verified | The API returned a requester-cleared attachment projection, and direct download returned bytes matching the fictional uploaded file's SHA-256. The iOS app's observed progress screen did not expose a download control in the accessibility tree, so Flutter download interaction remains unverified. |
| Coordinator duplicate review, charity report, requester-safe evidence, feedback/dispute, follow-up and closure in one end-to-end chain | Verified at API level; mobile handoff partial | Those server-side actions operated on the earlier fictional intake and final state appeared in the iOS app. They used verified API calls, not charity/coordinator mobile experiences. The newly submitted Android/iOS requests remain `Submitted` because no staff-side processing was performed for them. |

### Remaining acceptance work

Docker Desktop initially stopped with `no space left on device` while writing `vm/init.log`. Generated Xcode DerivedData, stale Gradle temporary files, and Flutter build outputs were cleared; source, installed simulator apps, Docker images, database volumes, and existing uncommitted work were preserved. The isolated PostgreSQL and API were restored, and `/ready` returned 200. A fresh Android debug APK and iOS Simulator build both succeeded from the updated source; Flutter build caches were cleaned again after the Android build to recover space.

Remaining verification: expose and exercise the requester-cleared evidence download from the app UI, and attempt a live cross-account progress request using the second fictional requester account to confirm the expected concealed 404. The current list screens showed only each account's own record, and API tests/source already cover the authorization boundary. These remaining checks do not invalidate the two platform app-driven intake journeys recorded above.
