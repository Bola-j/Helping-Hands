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
