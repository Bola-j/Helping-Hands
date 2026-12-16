# Helping Hands Mobile App — Scrum Plan, Product Requirements, and GitHub Issue Samples

## Proposed full requester journey for #142

Delivery dependency: requester API [#217](https://github.com/Bola-j/Helping-Hands/issues/217); parallel requester web delivery: [#218](https://github.com/Bola-j/Helping-Hands/issues/218).

#142 delivers separate requester registration/sign-in, minimum necessary new beneficiary or case intake, prior-help description with optional quantity/date/upload, authority and sharing confirmations, submission receipt, own-request list/detail/progress/history, cleared completion evidence and optional confirmation or dispute. A coordinator alone reviews duplicates and links existing profiles. Prior help does not automatically reduce remaining need; an unresolved dispute requires coordinator follow-up before affected-need resolution, and coordinator closure remains final. Charity reports and acceptance are reviewed claims, not independent proof. The API delivery ticket must complete before #142; the requester web ticket is a separate Project #5 delivery ticket. Flutter must handle validation, loading, session expiry, denied access, conflicts, unavailable service and uncertain submission without claiming success. Isolated fictional-data tests and a full Android/iOS rehearsal should inspect API and persisted state, recording only actual platform coverage, failures and reviewed PRs. This is planned work, not implemented behavior.

**Status:** Planning companion for the live Phase 1/Phase 2 backlogs. Phase 2 includes third-party requester workflows in Flutter (#142), beneficiary multi-need and progress/history (#146–#147), mobile CI/builds (#145), accessibility/RTL (#158), requirements/models (#159), and applying the agreed brand identity across Flutter (#211). Current assignments and milestones live in GitHub Project #5; refine estimates and dates with the team.

For cross-client Phase 1 closure, Phase 2 sequencing, delivery gates and open team decisions, see the [consolidated closure and Phase 2 plan](phase1-closure-and-phase2-plan.md). The mobile tickets below remain subject to team refinement and live Project #5 scheduling.

## 1. Product summary

### Product vision

Give beneficiaries and third-party requesters a clear, private mobile way to request assistance and follow only the requests they are authorized to submit or view.

### Mobile app boundary

The Flutter app targets **both Android and iOS**. Beneficiary account and single-need flows are Phase 1. Phase 2 adds third-party requester workflows alongside beneficiary multi-need intake and progress/history. Charity capacity, referral and outcome workflows remain on the web. Coordinator and administrator workflows remain on the web; donors and contributors are outside the mobile scope.

The mobile app is an additional client of the shared Helping Hands API. It does not replace the current Expo/React Native Web client, change API ownership, or add a second implementation of backend business rules.

Helping Hands records and coordinates assistance; charities or contributors arrange and provide assistance outside the platform. The app must not imply that Helping Hands receives, holds, purchases, stores, or delivers aid. An outcome report and a coordinator's acceptance are records and review, not independent proof of delivery.

### Primary user and value

| User | Need | Mobile value |
|---|---|---|
| Beneficiary | Request assistance and understand what is happening with their own request | Submit a request, keep its reference, see status/progress, and receive clear explanations of required actions or errors |
| Third-party requester | Submit a request for another person and follow only requests they submitted | Confirm authority and necessary sharing, receive a reference, and track their submitted request without exposing unrelated beneficiary information |

### Product goals

1. Make beneficiary self-service understandable on a phone.
2. Require the existing authority and information-sharing confirmations when submitting a request.
3. Show only the signed-in beneficiary's authorized information.
4. Reuse the shared API and established project terminology, requirements, and privacy rules.
5. Provide a tested, demonstrable cross-platform app using fictional data for course evaluation.

### Out of scope

- Charity, coordinator, administrator, donor, or contributor screens.
- Public browsing of requests, payment, aid custody/delivery, or charity inventory/accounting.
- Third-party intake before Phase 2; Phase 2 scope is tracked by issue #142.
- Offline writes or a claim that a request succeeded when the API response is unknown.
- Backend/database changes inside a Flutter feature. Raise API gaps as separate dependencies for the API owner and team to plan.

## 2. Product requirements

All requirements below are proposed and should be traced into the team's product backlog and mobile section of the SRS after review.

| ID | Requirement | Phase | Acceptance summary |
|---|---|---:|---|
| MPR-01 | Beneficiary registration | 1 | A person can create a beneficiary account using the existing API contract. The app explains that registration and sign-in are separate steps. |
| MPR-02 | Beneficiary session | 1 | A beneficiary can sign in and sign out. Session loading, expiry, invalid credentials, and API-unavailable states are distinguishable. Credentials are not persisted by the app. |
| MPR-03 | Single-need request | 1 | A signed-in beneficiary can submit one need with both required confirmations. The app validates input and shows the returned reference/status only after confirmed success. |
| MPR-04 | Own request list | 1 | A beneficiary can view their own submitted requests and an empty state. The app never exposes another beneficiary's records. |
| MPR-05 | Multi-need request | 2 | A beneficiary can select current catalog standards, add distinct needs and quantities, review the request, and submit it with the required confirmations. Invalid/stale catalog choices are explained. |
| MPR-06 | Request progress and detail | 2 | A beneficiary can open one of their requests and see its authorized status, needs, assigned portions, remaining work, and relevant next steps. |
| MPR-07 | Request history | 2 | A beneficiary can view history permitted by the API, including clarification or decision information relevant to them. Staff-only information and private evidence for unrelated records stay hidden. |
| MPR-08 | Safe failure handling | Both | Validation, unauthorized access, expired sessions, conflicts, timeouts, and unavailable API responses are shown clearly. An uncertain write is not automatically resubmitted as if it had never happened. |
| MPR-09 | Accessible mobile interaction | Both | Core flows support screen readers, clear labels, sufficient contrast, text scaling, keyboard navigation where applicable, and touch-sized controls. |
| MPR-10 | Cross-platform behavior | Both | The agreed core flows work on Android and iOS. Platform-specific limitations are documented and tested on available devices/simulators. |
| MPR-11 | Third-party requester workflow | 2 | A requester submits and follows only requests they created for another person, confirms authority and necessary sharing, sees safe validation/status, and cannot access unrelated records or private evidence. |

Use fictional people, accounts, requests, and attachments in demonstrations and automated tests. Do not include sensitive beneficiary data in logs, analytics, screenshots, crash reports, or local caches.

## 3. Project specifications

### 3.1 Architecture and integration

- **Mobile client:** Flutter and Dart; Android and iOS targets.
- **Backend:** existing ASP.NET Core API, PostgreSQL persistence, and private evidence storage. The mobile app calls the API; it does not connect directly to the database or object storage.
- **API contract:** confirm field names, status codes, authorization projections, pagination, and error formats against the Development OpenAPI document and API tests before implementing each feature.
- **Authentication:** current API uses HTTPS secure, HttpOnly, SameSite=Strict authentication and antiforgery cookies. The mobile client must retain the cookies, obtain an antiforgery token, send it on state-changing calls, and handle expiry. Validate this native-client behavior early for both platforms. The existing same-origin web proxy does not by itself prove that native mobile integration works.
- **Authorization:** trust the API as the authorization boundary; show only data returned to the current beneficiary. A hidden UI control is not an access-control mechanism.
- **Connectivity:** online request submission only. If the API is unavailable, explain the failure and preserve form data safely for the current screen; do not claim a write succeeded. Avoid automatic retries of non-idempotent writes unless the API provides a verified idempotency contract.
- **API changes:** if native cookie handling, CORS/deployment configuration, or a mobile flow needs backend support, create a separately reviewed dependency in the team's backlog. Do not quietly modify teammate-owned backend code.

### 3.2 Flutter source organization and coding style

Use a feature-oriented structure, small reusable widgets, typed request/response models, and a centralized API/session layer. Keep screens focused on presentation and user interaction; keep transport, validation, and response mapping out of widget build methods. Prefer null-safe Dart, explicit async error handling, descriptive names, and focused files.

Proposed starting structure (to refine with the team):

```text
lib/
  app/
  core/
    network/
    session/
    theme/
  features/
    auth/
    requests/
    progress/
  shared/
    widgets/
```

This is a proposed structure, not an implemented project. Avoid adding layers or dependencies without a concrete need. Keep API DTOs separate from presentation state when their responsibilities differ.

### 3.3 Visual design and tone

Apply the latest agreed Helping Hands brand identity from its approved source; adapt it for native layouts rather than copying desktop page layouts. [#211](https://github.com/Bola-j/Helping-Hands/issues/211) tracks the logo, palette, typography/fonts, iconography, components, app icon and splash/loading treatment. The values below describe the current mobile theme and are a comparison baseline, not a substitute for the approved brand source.

| Token | Existing web value | Proposed mobile use |
|---|---|---|
| Deep navy | `#15334A` | Headings, primary text, navigation |
| Teal | `#126B62` | Primary actions and links |
| Teal green | `#16675F` | Small emphasis and status accents |
| Light background | `#F6F9FA` | App canvas |
| Warm gold | `#F0C77A` | Limited accent for journey/attention cues |
| White | `#FFFFFF` | Cards and form surfaces |
| Blue-gray text | `#405966` | Supporting copy |
| Pale borders | `#D9E4E6` | Dividers and card/input boundaries |

Use plain, respectful language, clear page titles, visible status and error messages, simple cards, and uncluttered request steps. Avoid language that stigmatizes beneficiaries or suggests that platform review proves aid delivery. Confirm Arabic and right-to-left requirements with the team; they are not assumed by this draft.

### 3.4 Quality, privacy, and verification

- Unit tests: input validation, API error mapping, request/session state transitions.
- Widget tests: sign-in and request flows, loading/empty/error/confirmation states, accessibility labels.
- Integration tests: session plus write-token behavior, single-need submission and own-request visibility against safe fakes or isolated fictional services.
- Phase 2: broader integration coverage for multi-need submission, progress/history, denied access, stale versions, and unavailable dependencies.
- Never use a shared or production database/storage target for tests.
- Test Android and iOS behavior on available emulators/simulators and record actual platform/device coverage; don't claim an unrun platform was verified.

### 3.5 GitHub workflow and contribution evidence

- Add the mobile workstream to the existing Helping Hands GitHub Project/backlog, with issue links, priorities, dependencies, estimates, owners, dates, and Todo/In Progress/Done status.
- Use feature branches and link each implementation PR to its issue. Phase 2 requires a separate dedicated branch for each feature, merged into main only after the feature is finished and reviewed.
- Each student must make genuine code contributions through their own Git identity. Issues, docs, and assignments do not substitute for code contribution evidence.
- Keep Scrum meeting notes, milestones, sprint review outcomes, actual test results, and blockers in the repository after the team accepts the plan.
- User approval is required before any future commit, push, or PR from this work. This document does not create GitHub issues or send a PR.

## 4. Scrum plan

### Phase 1 — Implementation baseline and contribution

**Course schedule provided:** no labs during 21–26 November 2026; use that period to develop Phase 1. Evaluation discussions are scheduled for 28 November–3 December 2026. This plan does not claim any deliverable has already been completed.

**Sprint goal:** demonstrate a working Flutter beneficiary path on **both Android and iOS**. A successful build alone is not enough: registration/sign-in, single-need submission, and own-request viewing must work on each platform. Prioritize this complete path over extra screens.

**Phase 1 demo acceptance:**

1. Build and launch the app on an agreed Android device/emulator **and** iOS simulator/device.
2. On each platform, register a fictional beneficiary, then sign in separately.
3. On each platform, submit one single-need request with both required confirmations.
4. On each platform, show the returned request reference/status and the beneficiary's own request list.
5. Show at least validation, loading, empty, session-expired, denied, and API-unavailable states.
6. Demonstrate through the shared API using isolated fictional data; explain the cookie/antiforgery integration and known limitations.

If the complete beneficiary flow works on only one platform, Phase 1's cross-platform demo acceptance is **not met**. Record a platform gap as a blocker and keep the related issue open; do not count the gap record as successful acceptance.

**Phase 1 course evidence:**

- Active GitHub Issues and Project tracking for mobile tasks, estimates, priorities, owners, due targets, and progress.
- Feature branch/PR workflow and visible individual code contribution under the student's own Git identity.
- Basic GitHub Actions workflow for Flutter formatting/analyze/test and an Android build; add iOS build where an available macOS runner permits it.
- Reproducible setup/demo guide and a sprint review note with actual results, limitations, and follow-up actions.
- Do not present the mobile beneficiary demo as the team's complete charity-to-referral workflow or full-app rehearsal.

**Phase 1 backlog candidates:** see MOB-P1-01 through MOB-P1-06 below. Refine estimates and assignees with the team; this document does not assign work or create issues.

### Phase 2 — Comprehensive engineering, Agile, and DevOps

**Sprint goal:** after the web UI/UX redesign is approved as the Phase 2 entry gate, deliver the agreed beneficiary and third-party requester features through feature-first branches, apply the approved web design, and provide comprehensive tests, system models/specification, automated CI/CD, and release/distribution evidence for Android and iOS.

**Required feature-first rule:** one dedicated branch per feature; complete and verify the feature; open a linked PR for team review; merge into main only after required review and checks. The student must personally implement at least two features. Candidate Flutter features are MOB-P2-F1, MOB-P2-F2 and MOB-P2-F3; the redesign is a separate web planning/delivery dependency.

**Phase 2 backlog candidates:**

- Feature 1: catalog-based multi-need request composer.
- Feature 2: beneficiary request details, progress, and history.
- Feature 3: third-party requester submission and own-submission follow-up, tracked by #142.
- Brand update: apply the current approved identity across mobile logo/wordmark, fonts, colors, icons and app launch assets in #211.
- Phase 2 entry prerequisite: approve the new web UI/UX redesign in [#209](https://github.com/Bola-j/Helping-Hands/issues/209) before starting Phase 2; implement the approved redesign under [#210](https://github.com/Bola-j/Helping-Hands/issues/210). Responsive issue #141 does not replace this redesign.
- Supporting issues: full test suite, requirements/UML models, Android+iOS CI builds, release/distribution, and final rehearsal.

**Relative iterations (dates set with the project team):**

| Iteration | Goal | Planned evidence |
|---|---|---|
| P2-A — Stabilize | Confirm API/session and requirements; establish Flutter analysis, test, and build baseline | Reviewed mobile requirements/model, session spike result, green baseline workflow |
| P2-B — Feature 1 | Implement multi-need intake on its own branch | Valid and invalid submissions, tests, linked PR/review/CI |
| P2-C — Feature 2 | Implement progress/history on its own branch | Own-record and denied-access scenarios, tests, linked PR/review/CI |
| P2-D — Release | Regress, model, deploy/distribute, and prepare final lab | Android/iOS release evidence, live API connection, final demo, review and retrospective |

Exact dates, estimates, team capacity, and the final-lab date are not supplied here; set them during joint backlog refinement rather than treating these iterations as calendar commitments.

### Definition of Done

A mobile issue is Done when its acceptance criteria are demonstrated; the implementation is on the right feature branch; relevant tests pass; authorization, privacy, and meaningful failure states are checked; docs/models are updated when needed; required CI is green; and the result can be reproduced with fictional data. A merged partial implementation is not automatically complete.

## 5. Sample technical GitHub issues

The feature outlines below are acceptance references for the mobile workstreams. Phase 1 tickets #139, #140 and #151–#157 are tracked in Project #4. Phase 2 feature outlines map to live issues #142 and #146–#147; supporting work maps to #145 and #158–#159, plus brand alignment #211. Current issue descriptions, labels, assignments and milestones on GitHub are authoritative. Estimates and due dates remain unset pending team refinement.

### Phase 1 issue drafts

#### MOB-P1-01 — Bootstrap Flutter app for Android and iOS

**Type:** Foundation · **Priority:** High · **Estimate/owner/due date:** team to set · **Dependencies:** agree Flutter SDK and available devices/runners.

**Description:** Create the mobile app shell and a small beneficiary navigation structure without changing the existing web app or API.

**Acceptance criteria:**
- App builds and starts on an agreed Android emulator/device and iOS simulator/device.
- Project has a documented Flutter SDK/tooling requirement and repeatable local run steps.
- Shared theme and feature-oriented directory foundation exist.
- No credentials or environment-specific secrets are added to source control.

#### MOB-P1-02 — Prove native API session and antiforgery behavior

**Type:** Security/integration spike · **Priority:** Blocker for API writes · **Estimate/owner/due date:** team to set · **Dependencies:** existing API auth routes and isolated HTTPS stack.

**Description:** Verify that native Android and iOS clients can register, retain the required cookies, obtain and send the antiforgery token, sign in separately, and handle expiry using the current API contract.

**Acceptance criteria:**
- Registration, separate sign-in, an authenticated read, and an antiforgery-protected write succeed on both Android and iOS against isolated fictional test data.
- State-changing calls send the required token and cookie; no credential is saved in app preferences/logs.
- Unauthenticated, expired, denied, and unavailable outcomes are distinguishable.
- Any necessary API/CORS/origin/deployment change is recorded as a separate backend dependency for team approval; this issue does not modify API code. If either platform is blocked, keep this issue open and do not mark the Phase 1 cross-platform demo complete.

#### MOB-P1-03 — Implement beneficiary registration and sign-in

**Type:** Feature · **Priority:** High · **Estimate/owner/due date:** team to set · **Dependencies:** MOB-P1-01, MOB-P1-02.

**Description:** Provide a clear beneficiary account creation, sign-in, current-session, and sign-out flow.

**Acceptance criteria:**
- Registration uses the beneficiary-specific endpoint and reports the returned reference.
- Registration does not imply automatic sign-in; sign-in is a separate step.
- Validation, duplicate/invalid account response, busy state, and network failure are handled.
- Passwords are not stored by the client; sign-out clears client session state.

#### MOB-P1-04 — Submit a single-need request and show own requests

**Type:** Feature · **Priority:** High · **Estimate/owner/due date:** team to set · **Dependencies:** MOB-P1-02, MOB-P1-03, API single-need route.

**Description:** Let the signed-in beneficiary submit one need and see the resulting reference/status and their own request list.

**Acceptance criteria:**
- Submit is unavailable until required description/validation and both authority/sharing confirmations are satisfied.
- API success displays the returned reference/status and refreshes the own-request list.
- Validation, permission, session, conflict, and API-unavailable responses do not display false success.
- The view does not expose another beneficiary's requests or unrelated private evidence.

#### MOB-P1-05 — Add Phase 1 Flutter checks and GitHub Actions baseline

**Type:** Quality/CI · **Priority:** High · **Estimate/owner/due date:** team to set · **Dependencies:** MOB-P1-01.

**Description:** Add meaningful checks for mobile foundation and Phase 1 beneficiary behavior.

**Acceptance criteria:**
- Workflow runs formatting, static analysis, relevant unit/widget tests, and Android build on pushes and PRs.
- iOS build is checked on macOS runner where configured; limitations are documented.
- Tests cover user-visible behavior/failures and use only fictional, isolated data.
- CI results are linked from the issue/PR; no skipped check is reported as passing.

#### MOB-P1-06 — Prepare Phase 1 mobile demo and contribution evidence

**Type:** Demo/course evidence · **Priority:** High · **Estimate/owner/due date:** team to set · **Dependencies:** MOB-P1-01 through MOB-P1-05 as refined.

**Description:** Make the app demo reproducible and prepare the mobile contribution evidence for the Phase 1 lab discussion.

**Acceptance criteria:**
- Setup, run, fictional account, and demo steps are documented.
- GitHub Project shows linked tasks, actual owner/status/priority/date/estimate fields.
- The student's own code contribution is visible in commits and linked feature branch/PR evidence.
- Review note states what was demonstrated, actual checks, platform/device coverage, limitations, and follow-up work.

### Phase 2 feature issue references

#### MOB-P2-F1 — Build catalog-based multi-need request composer (#146)

**Type:** Feature · **Priority:** High · **Estimate/owner/due date:** team to set · **Dedicated branch:** `phase2/mobile-multi-need-intake` · **Dependencies:** MOB-P1-04, verified catalog and multi-need API contracts.

**Description:** Let a beneficiary select current catalog standards, add distinct needs/quantities, review the complete request, and submit it.

**Acceptance criteria:**
- Current catalog choices and component/unit information are presented clearly.
- User can add/remove needs and quantities within API limits; duplicate/invalid entries are prevented or explained.
- Submission includes required confirmations and the exact selected standard versions.
- Stale selection, validation, session expiry, API failure, and successful generated reference have clear outcomes.
- Unit/widget/API-contract tests cover the normal and failure paths; only the beneficiary's own request is shown.
- Feature is complete and reviewed on its dedicated branch before merging.

#### MOB-P2-F2 — Show beneficiary request progress and history (#147)

**Type:** Feature · **Priority:** High · **Estimate/owner/due date:** team to set · **Dedicated branch:** `phase2/mobile-request-progress` · **Dependencies:** MOB-P1-04, verified progress/history projections.

**Description:** Let a beneficiary open one of their requests and understand its status, separate needs, assigned portions, remaining work, and allowed history.

**Acceptance criteria:**
- List and detail screens load only requests authorized for the signed-in beneficiary.
- Progress and history use the API's beneficiary-safe response projection.
- Loading, empty, not-found/concealed, expired session, denied, and unavailable cases are understandable.
- No coordinator-only notes or unrelated participant/evidence data are displayed.
- Unit/widget/integration tests cover successful and denied/unavailable access.
- Feature is complete and reviewed on its dedicated branch before merging.

#### MOB-P2-F3 — Support third-party requester workflows (#142)

**Type:** Feature · **Priority:** High · **Estimate/owner/due date:** team to set · **Dedicated branch:** team to set · **Dependencies:** approved third-party requirements, requester API contract, and any required backend authorization work.

**Description:** Let a requester submit an assistance request on behalf of another person and follow only requests they submitted, without exposing unrelated beneficiary information.

**Acceptance criteria:**
- Third-party requester access is distinct from beneficiary self-service and follows the approved API contract.
- Requester confirms authority and necessary sharing before submission and can follow only requests they submitted.
- Unrelated beneficiary details and private evidence are not exposed.
- Validation, session expiry, denied/unrelated-record access, API conflict and unavailable-service states are clear and never presented as success.
- Tests cover submission and ownership/authorization failures using isolated fictional data.
- Missing backend capability is tracked separately with explicit authorization criteria before the mobile feature depends on it.
- Feature is complete and reviewed on its dedicated branch before merging.

### Phase 2 supporting issue references

#### Flutter CI, tests and release evidence (#145)

Cover the beneficiary and third-party requester flows, important failure paths, configured Android/iOS checks, safe release configuration, and actual build/distribution evidence. Record platform gaps rather than implying untested coverage.

#### Accessibility and Arabic/RTL review (#158)

Review core mobile screens for screen-reader labels, contrast, text scaling, touch use and English/Arabic direction/layout. Record actual platform coverage and unsupported behavior.

#### Mobile requirements and system models (#159)

Trace beneficiary and third-party requester flows to shared requirements and API projections. Keep use-case, sequence, component/deployment and relevant domain models consistent with implemented behavior; identify missing API capabilities separately.

## 6. Dependencies and open decisions

| Decision/dependency | Proposed handling |
|---|---|
| Flutter SDK and package choices | Agree versions/dependencies during refinement; prefer the smallest set needed and document why each nonstandard dependency is used. |
| Native cookie + antiforgery support | MOB-P1-02 was the Phase 1 native session spike. Recheck its evidence when changing API origins or deployment; track any backend contract change separately. |
| Arabic and right-to-left support | Included in Phase 2 review issue #158; agree Arabic content review and record the actual device/simulator coverage. |
| Android/iOS test availability | Identify real devices/simulators and CI runner limits. Record tested platform versions; do not imply parity without evidence. |
| Live deployment definition | Confirm API hosting plus mobile beta distribution vs app-store release. Obtain signing/accounts through the team; never put secrets in the repository. |
| Estimates and target dates | Refine jointly on Project #5; no calendar commitments are set in this plan. Current assignees, labels, statuses and milestones on the live board are authoritative. |
| Shared API dependencies | Confirm authorization projections and contracts for beneficiary and third-party requester workflows; track required backend changes separately from Flutter implementation. |

## 7. Project references

- [Business Requirements Document](https://github.com/Bola-j/Helping-Hands/blob/main/docs/BRD.md)
- [Product Requirements Document](https://github.com/Bola-j/Helping-Hands/blob/main/docs/PRD.md)
- [Software Requirements Specification](https://github.com/Bola-j/Helping-Hands/blob/main/docs/SRS.md)
- [Phase 1 Scrum roadmap](https://github.com/Bola-j/Helping-Hands/blob/main/docs/api-demo-scrum-roadmap.md)
- [Full-app Scrum roadmap](https://github.com/Bola-j/Helping-Hands/blob/main/docs/scrum-roadmap.md)
- [API v1 plan](https://github.com/Bola-j/Helping-Hands/blob/main/docs/api-v1-plan.md)
- [API demo walkthrough](https://github.com/Bola-j/Helping-Hands/blob/main/docs/api-demo-walkthrough.md)
- [Current Flutter color tokens](../mobile/lib/core/theme/app_colors.dart)
- [Current Flutter text theme](../mobile/lib/core/theme/app_theme.dart)
- [Current Flutter logo/icon asset](../mobile/assets/icons/helping-hands.svg)
- [Phase 1 GitHub Project](https://github.com/users/Bola-j/projects/4)
- [Phase 2 GitHub Project](https://github.com/users/Bola-j/projects/5)

## 8. Handoff

Use this plan alongside the live GitHub issues and Project #5. The approved Phase 2 mobile scope and milestone mapping are tracked there; confirm any further changes with the team, refine estimates and dates, and record the agreed sprint schedule. This document is a local planning reference; no commit, push, PR, or deployment was performed.
