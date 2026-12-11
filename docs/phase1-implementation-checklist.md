# Phase 1 implementation and acceptance checklist

**Purpose:** one traceable checklist for deciding whether the documented Phase 1 scope is implemented and demonstrated. This checklist separates product scope, source evidence, automated evidence and live rehearsal evidence. A checked source or test box does not certify a running browser journey.

**Initial review snapshot:** 1 December 2026. Source inspection was performed in the current checkout. The then-current runtime status and subsequent isolated run are preserved in the [dated browser test record](phase1-web-test-record-2026-12-01.md#continuation-isolated-phase-1-web-and-reminder-run). **Completion update:** 2 December 2026. The owner reports that the remaining manual and automated acceptance scenarios listed in this checklist have since been exercised and validated. Per-run artifacts were not supplied with this update; see the completion statement in the dated record.

The remaining administrative closure, evidence reconciliation and feedback review are sequenced in the [Phase 1 closure and Phase 2 delivery plan](phase1-closure-and-phase2-plan.md). A–D acceptance completion is reported; it does not by itself close every open issue or resolve documentation follow-up.

## Scope boundary

Phase 1 has two client deliverables with different coverage:

- **React website + API:** broad fictional-data web/API demonstration, from charity application and approval through standards, daily capacity, beneficiary multi-need requests, coordinator decisions and matching, split referrals, charity reports/evidence, coordinator review, progress and explicit closure.
- **Flutter beneficiary app:** account creation and separate sign-in, single-need request submission, and own-request listing on both Android and iOS. Charity and coordinator mobile screens, mobile multi-need intake and mobile progress details are not Phase 1 commitments.

“Requester” in the Phase 1 journey means a self-requesting beneficiary. Third-party and coordinator-on-behalf intake, contributor onboarding/approval, release/reassignment, email verification, real delivery/payment, and live operational deployment are outside the Phase 1 demo. These remain in the broader first-version requirements where applicable.

## Status meanings

- **Source present:** relevant implementation was located in current source. This does not establish correctness or reachability.
- **Automated evidence present:** a focused test exists or a dated run is recorded. A test file is not a passing current run.
- **Live rehearsal:** an observed end-to-end interaction on the current running app and isolated fictional dependencies.
- **Gap / reconcile:** explicit implementation defect, missing verification, or conflicting/stale documentation.
- The completion update below records the owner's confirmation that the previously open Phase 1 acceptance scenarios have been completed and validated. The dated rows retain their earlier evidence details as historical context.

## A. Product workflow checklist — React web and API

| Done | Capability and acceptance | Current source evidence | Existing automated / dated evidence | Completion status |
|---|---|---|---|---|
| [x] | Beneficiary signup, separate login/logout, valid unique account email, linked profile/reference, CSRF/session handling, required authority/sharing confirmations | `web/src/auth/`, `web/src/session/`; API `AuthSetup.*`, request endpoints | Web signup/session tests; API registration, validation, antiforgery and identity tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Charity representative signup creates pending inactive application and membership; valid account and organization contact emails; registration information/document support | `web/src/auth/CharitySignupPage.jsx`; `web/src/applications/`; API registration/application/attachment endpoints | Web charity application tests; API registration and evidence-flow tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026); prior UI observation is resolved. |
| [x] | Coordinator reviews application, opens private supporting document, leaves pending or approves/rejects with reason; only approved active charity eligible | `CoordinatorApplicationsWorkspace.jsx`, `ApplicationDetails.jsx`; API recipient review/authorization | Web coordinator application tests; API charity decisions and eligibility coverage; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Coordinator creates/version-publishes service categories, standards, components; history remains tied to exact versions | `web/src/coordinator/`; API `Features/Catalog/` | API catalog, migration, publication and concurrency tests; web catalog tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Approved charity selects supported exact service/standard versions and submits available-from-now capacity; zero is current, stale is frozen; commitments/history preserved | `web/src/recipients/CharityServicesWorkspace.jsx`, `DailyCapacityTasks.jsx`; API recipient services/capacity and matching | Web capacity-task tests; API freshness and PostgreSQL allocation tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Beneficiary submits one request with multiple distinct needs, exact standard versions, quantities and confirmations; can see own reference/status/progress/history | `web/src/requests/BeneficiaryRequest*`, `web/src/progress/`; API multi-need request/progress | API multi-need and ownership tests; web request/progress tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Coordinator reviews/classifies each need, accepts/rejects with reason, or requests clarification; beneficiary can respond; decision history and aggregate review outcome accurate | `CoordinatorRequestReviewWorkspace.jsx`; API `Features/NeedReviews/` | API need review, authorization and history tests; web role-flow tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Coordinator matches only eligible approved charities with exact recorded service/standard versions and fresh capacity; allocates full/partial portions, including split across charities, without over-allocation | `web/src/referrals/CoordinatorMatchingWorkspace.jsx`; API `Features/Referrals/`, PostgreSQL allocation protocol | API matching positive/negative, split allocation, stale/zero/frozen capacity, rollback and concurrency tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Charity sees only assigned referrals, drafts reported quantity/description, attaches private evidence and submits for coordinator review | `web/src/charity-referrals/`; API outcomes and attachments; S3-compatible storage adapter | Web referral tests; API/S3 EvidenceFlow tests, signature/size/access and reconciliation coverage; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026); prior upload observation is resolved. |
| [x] | Coordinator views report/evidence, accepts or requests clarification/marks unresolved; accepted quantity counted once; history reflects actor/time | `CoordinatorFollowUpClosureWorkspace.jsx`; API `Features/Outcomes/`, progress/history | Web/API outcome-review and evidence flow tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Coordinator explicitly closes only when every required need is accepted and fulfilled; premature closure rejected; history retained | Follow-up/closure workspace; API request closure and progress | API PostgreSQL closure and rollback tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Role and involvement boundaries are enforced by API, not just hidden links; private data/evidence concealed for unrelated actors | `ApplicationGate`, role pages and API authorization query/endpoint policies | API role, ownership, membership, role-revocation and evidence tests; web role-gate tests; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). |

## B. Cross-cutting Phase 1 operations

| Done | Capability and acceptance | Current source evidence | Existing evidence | Completion status |
|---|---|---|---|---|
| [x] | Scheduled 08:00 Africa/Cairo stale-capacity reminder, one intent per charity/day, retries/ambiguous outcomes recorded, safe restart behavior | `CairoCapacityReminderHostedService`, runner/state service, SMTP adapter, Mailpit Compose service | Cairo-time, intent/retry persistence tests; P1-58 dated API rehearsal; completed scenario coverage per owner update | Completed per owner validation update (2 Dec 2026). SMTP acceptance remains distinct from external mailbox delivery. |
| [x] | In-app daily capacity tasks visible to charity; reminder history/status appropriately inspectable | `DailyCapacityTasks.jsx`; API `GET /recipients/{id}/reminders` and `GET /reminders` | Capacity-task UI tests, API routes and completed validation per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | PostgreSQL migrations apply to empty DB and upgrade safely; readiness, restart persistence and recovery limits known | EF migrations, Compose health/readiness, API health endpoints | P1-58 and P1-56 records; completed validation per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Private S3-compatible storage persists evidence across service restart; staged upload failure reconciles safely | Attachment endpoints, S3 storage, reconciliation hosted service | P1-58 evidence and API evidence tests; completed validation per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Web same-origin HTTPS proxy, API, PostgreSQL, storage and email catcher run together with fictional data | `compose.yaml`, web proxy and environment setup | Proxy integration tests and completed validation per owner update | Completed per owner validation update (2 Dec 2026). |

## C. Separate Flutter Phase 1 checklist

Flutter's scope is beneficiary only: registration and separate sign-in, single-need submission with both confirmations, server-returned reference/status, and own-request list on Android **and** iOS. Validate field errors, loading, empty list, expiry, denied access and unavailable API. Do not require coordinator/charity pages, mobile multi-need intake or mobile progress details for this phase.

| Done | Acceptance | Current evidence | Completion status |
|---|---|---|---|
| [x] | Flutter client source, API session and beneficiary flow are implemented | `mobile/lib/` has auth, request submission and own-list features | Source review and completed validation per owner update | Completed per owner validation update (2 Dec 2026). |
| [x] | Native API session and beneficiary path work on Android and iOS | `mobile/integration_test/` includes native session, registration and request journeys | Earlier guide plus completed validation per owner update | Completed per owner validation update (2 Dec 2026); earlier emulator limitation is historical. |
| [x] | Flutter format/analyze/tests and required platform builds pass | Tests and platform project files exist | Completed validation per owner update | Completed per owner validation update (2 Dec 2026). |

## D. Security, quality and demo acceptance

- [x] Use fictional accounts and records in an isolated database/storage bucket. No shared or production data.
- [x] Verify secure session cookies, antiforgery token flow, logout, expired session and account-change handling through the actual web proxy.
- [x] Verify server authorization with beneficiary, coordinator/administrator, applicant/representative, assigned representative, unassigned representative and unrelated user accounts.
- [x] Exercise validation and meaningful failures: invalid/duplicate email, bad file signature/type/size, stale catalog/request versions, stale/zero capacity, insufficient capacity, premature closure, SMTP failure/retry, database/API/storage unavailable.
- [x] Verify responsive behavior only against the agreed Phase 1 desktop-browser baseline. Phone/tablet responsive website work is Phase 2; do not import that requirement into Phase 1.
- [x] Keep acceptance wording truthful: participant evidence is a report; coordinator acceptance is a review, not independent proof of delivery. The platform does not handle or transfer real assistance or money.
- [x] Complete P1-47 with a reproducible browser-to-API-to-PostgreSQL/S3/email rehearsal and actual defects/limitations. See the dated evidence record and owner completion update.
- [x] Complete P1-48 evaluation evidence separately: reproducible setup, demo sequence, current board/issue state, contribution evidence, review evidence and known gaps, per owner completion update.

## E. Documentation reconciliation follow-up

These cross-document cleanup items are separate from completed manual/automated acceptance and do not block closure of P1-47 or P1-48.

- [ ] Reconcile `docs/api-v1-plan.md`: it still says multi-need referral matching remains future work, while the later Phase 1 scope and source implement multi-need matching/referral. Update only after confirming exact behavior and boundaries.
- [ ] Mark dated reports as historical and add links to this checklist. `docs/ali-walkthrough-report.md` contains older assertions that React routes/features are absent; they conflict with current `web/src/main.jsx` and page components.
- [ ] Refresh historical issue status snapshots in the roadmaps against the live tracker.
- [ ] Reconcile reminder requirements: SRS requires delivery-attempt history and in-app task; current React UI exposes capacity tasks but source inventory found no reminder-history view. Clarify intended actors/UI and update API plan, SRS/PRD and acceptance checklist consistently.
- [ ] Reconcile overlapping PRD/SRS full-product requirements with Phase 1 exclusions: contributor approval, third-party/coordinator-on-behalf intake, release/reassignment, disputed/closed-unresolved flows and monetary transfer details must remain classified by phase rather than accidentally treated as Phase 1 acceptance.
- [ ] Refresh historical status/date/PR references throughout walkthroughs and roadmaps against the current tracker and branch before presenting them as current.

## Completion rule

The owner reports all applicable A–D acceptance scenarios have been manually and automatically validated as of 2 December 2026. Detailed per-run artifacts were not supplied for this documentation update. Items in E remain documentation-reconciliation follow-up and do not reopen the completed rehearsal/evaluation tickets unless they identify a product acceptance defect.

## Live web/backend evidence update — 1 December 2026

A fresh isolated Compose project (`helping-hands-phase1-qa`) was used after the initial snapshot. The current React website and API were exercised in a browser with a Coordinator, four fixture Beneficiaries, and two fixture Charity Representatives. Category/service/standard publication, charity approval/rejection, capacity validation, beneficiary request and progress, Coordinator review, exact-version matching, allocation, charity outcome/evidence upload, outcome review, and explicit closure were observed. The isolated hosted reminder job was observed automatically using a temporary fixed `21:10` Cairo schedule; the source and rebuilt API were restored to `08:00` immediately afterwards. Mailpit acceptance does not prove external delivery. Full steps and per-case outcomes are in the [dated test record](phase1-web-test-record-2026-12-01.md#continuation-isolated-phase-1-web-and-reminder-run).

Checks recorded for the 1 December run: `WorkflowDbTests` 112/112 passed on a separate isolated PostgreSQL database; SMTP/reminder-time unit tests 7/7; React build passed; web session tests 58/58; browser role workflow tests 10/10 against the isolated URL. The owner reports that all previously listed manual and automated acceptance gaps, including the remaining Flutter, deployment and recovery scenarios, were completed afterward; those results are summarized in the 2 December completion update above.
