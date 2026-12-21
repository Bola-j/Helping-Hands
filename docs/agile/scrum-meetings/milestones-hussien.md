# Hussien Okely — Mobile milestones

## Purpose and scope

The mobile work provides a Flutter app for Android and iOS. A beneficiary can create an account, sign in, request assistance and follow their own requests. Phase 2 also provides a separate path for a third-party requester to submit and follow requests for another person.

The app calls the shared API. It does not access the database or private storage directly. Charity, coordinator and administrator work stays on the web. Assistance is arranged outside Helping Hands. A report or review in the app does not prove that assistance was delivered.

The milestones below group the recorded work by phase. The team should confirm sprint dates, owners and acceptance decisions on the shared board. The grouping is a summary of the mobile work and does not establish the team's sprint calendar.

## 1. Mobile planning

**Goal** — Define what the app should do and how it fits the shared system.

**Deliverables** — A mobile Scrum plan covering user roles, product requirements, technical tasks, dependencies and acceptance criteria.

**Review criteria**

- Explain the beneficiary journey and the boundary between mobile and web work.
- Identify the shared API and the session, ownership and confirmation requirements.
- Separate Phase 1 work from the additional Phase 2 features.

**Evidence** — [Mobile Scrum plan](../../mobile-app-scrum-plan.md).

## 2. Phase 1 — Beneficiary demo

**Goal** — Let a fictional beneficiary complete the first request journey.

**Deliverables**

- Flutter Android and iOS project with reusable controls and English/Arabic support.
- Registration followed by separate sign-in, session handling and sign-out.
- Home and own-request list, including a successful empty state.
- Single-need form, authority and sharing confirmations, and the server's receipt.
- Automated checks and a repeatable demo guide.

**Dependencies** — A reachable HTTPS API, trusted certificate, disposable database and suitable mobile tooling.

**Review criteria** — Create a fictional account, sign in, submit one need with both confirmations, and find the returned reference in the account's request list. Show validation and explain how session and API failures differ from an empty list.

**Evidence** — [Foundation](https://github.com/Bola-j/Helping-Hands/commit/7cf3017), [sessions](https://github.com/Bola-j/Helping-Hands/commit/e55a17f), [registration](https://github.com/Bola-j/Helping-Hands/commit/b5cca1d), [request submission](https://github.com/Bola-j/Helping-Hands/commit/682ff1b), [demo guide](../../../mobile/docs/phase-1-demo-guide.md) and [verification record](../../../mobile/docs/issue-156-verification.md).

## 3. Phase 2 — Expanded mobile workflows

**Goal** — Support more than one need, explain request progress and provide a distinct requester journey.

**Deliverables**

- Approved brand styling, logo and platform launch assets.
- A catalog-based composer with quantities, review and confirmations.
- Authorized request details, progress and history with safe status wording.
- A third-party requester path with separate registration, intake and own-submission follow-up.
- Accessibility and Arabic layout improvements.

**Dependencies** — Approved brand assets and the shared API's catalog, ownership, requester and confirmation contracts.

**Review criteria** — Show a beneficiary selecting current standards and receiving a server reference. Show a requester submitting for another fictional person and viewing only their own submissions. Explain stale selections, expired sessions and uncertain writes.

**Evidence** — [Brand](https://github.com/Bola-j/Helping-Hands/commit/103eb59), [multi-need](https://github.com/Bola-j/Helping-Hands/commit/0fd7c38), [progress](https://github.com/Bola-j/Helping-Hands/commit/1147464), [requester](https://github.com/Bola-j/Helping-Hands/commit/2ad57f2), [accessibility review](../../mobile-issue-158-accessibility-review.md).

## 4. Phase 2 — Verification and handoff

**Goal** — Make the mobile work reproducible and understandable for review.

**Deliverables** — Regression checks, Android and unsigned iOS build evidence, release instructions, requirements traceability and editable system models.

**Review criteria**

- Inspect the CI run and its recorded revision.
- Follow the isolated smoke instructions and distinguish automated API checks from manual screen review.
- Trace requirements to screens, API routes and tests.
- Identify signing, distribution and device checks still outstanding.

**Evidence** — [Release guide](../../../mobile/docs/phase-2-release-guide.md), [CI run 80](https://github.com/Bola-j/Helping-Hands/actions/runs/49782666511), [requirements and models](../../../mobile/docs/requirements-and-system-models.md).

## Review record

Repository evidence is linked above. Team acceptance, meeting dates, feedback and retrospective decisions remain to be recorded by participants.
