# Hussien Okely — Flutter mobile app walkthrough and deliverables

**Prepared:** 23 November 2026  
**Audience:** Hussien Okely (`HussienOkely`)  
**Responsibility:** Cross-Platform Mobile App Dev
**Purpose:** Walk the team through the current app and backend-supported workflows, define the Flutter mobile slice, and make its tickets and evidence expectations clear.

## Current state to explain

The intended mobile client is a distinct Flutter app using the shared ASP.NET Core API. The repository currently has no Flutter project. Therefore there is no mobile workflow to demonstrate yet: the Phase 1 Flutter tickets are foundations and planned deliverables, not completed app features.

The current `web/` application is the browser prototype and is scheduled for replacement by a JavaScript React website. Do not present it as the Flutter app. The backend does support beneficiary registration/sign-in, a public single-need request path and an own-request listing projection, with API behavior and broader charity/referral/outcome flows described in the [API demo walkthrough](api-demo-walkthrough.md). The [P1-58 rehearsal record](p1-58-backend-rehearsal.md) documents an API-client run against isolated services, not an Android/iOS device walkthrough.

Phase 1 mobile scope is deliberately small: beneficiary registration/sign-in, one single-need request, and listing the signed-in beneficiary's own requests. Phase 2 adds third-party requester workflows, beneficiary multi-need intake, own-request details, progress and history, accessibility and Arabic/RTL review, and release checks. Charity capacity and referral/outcome workflows stay on the web. Before Phase 2 web implementation, the team approves a new web UI/UX redesign. Both phases use fictional data; the app coordinates assistance and does not transfer aid or independently verify delivery.

## Suggested walkthrough

1. **Orient the audience:** show the repository's current client split and explain that Flutter is planned but not present. Identify the browser prototype as a separate client and do not imply its screens are native mobile screens.
2. **Walk the API contract:** in [the API demo walkthrough](api-demo-walkthrough.md), show the beneficiary registration and separate login contract, antiforgery-protected single-need submission, generated reference/status, and own-request read. Explain the relevant session, ownership, validation and failure states the mobile client must preserve.
3. **Explain the first Flutter increment:** start with [shared UI #151](https://github.com/Bola-j/Helping-Hands/issues/151) and [native sessions #139](https://github.com/Bola-j/Helping-Hands/issues/139), then follow the beneficiary screen, test and demo tickets [#152–#157](mobile-app-scrum-plan.md#phase-1--working-beneficiary-demo-project-4). [#140](https://github.com/Bola-j/Helping-Hands/issues/140) is the umbrella acceptance. The app must not report success until the API confirms the write or expose other beneficiaries' requests.
4. **Preview the Phase 2 mobile workflows:** use #142 and #145–#147/#158–#159 to show third-party requester and beneficiary capabilities after requirements/API dependencies are ready. Charity flows remain web workflows.
5. **Close with platform evidence:** record the actual Android and iOS device/simulator, session and workflow outcomes, automated checks, build artifacts, and anything unavailable or unverified. A Flutter build or API test alone is not a device workflow.

## Hussien's tickets and expected deliverables

### Phase 1 — Project #4

| Ticket | Expected deliverable |
| --- | --- |
| [P1-MOB-01 #139](https://github.com/Bola-j/Helping-Hands/issues/139) | Create Flutter project and document local Android/iOS run setup; prove native cookie and antiforgery session behavior for registration or login, authenticated read, protected write, logout, expiry, denied access and unavailable API on Android and iOS. Keep credentials out of preferences/logs and record device/simulator plus limits. |
| [P1-MOB-02 #140](https://github.com/Bola-j/Helping-Hands/issues/140) | Deliver beneficiary signup, separate sign-in/out, required authority/sharing confirmations, single-need request submission, server-confirmed reference/status and own-request listing. Cover validation, duplicate signup, expired/unauthenticated session, denied access, conflict and unavailable API; add focused fictional-data widget/service tests and Android/iOS execution evidence. |

### Phase 2 — Project #5

| Ticket | Expected deliverable |
| --- | --- |
| [P2-MOB-04 #145](https://github.com/Bola-j/Helping-Hands/issues/145) | Flutter format/analyze/test checks and Android CI build; iOS CI where a macOS runner is available; documented reviewable demo builds and actual tested device/simulator coverage. Keep signing secrets out of source. |
| [P2-MOB-05 #146](https://github.com/Bola-j/Helping-Hands/issues/146) | Catalog-backed multi-need composer with distinct services, selected standard versions and quantities; authority/sharing confirmations, stale/invalid selection handling, server-confirmed submission, and fictional-data success/failure tests. |
| [P2-MOB-06 #147](https://github.com/Bola-j/Helping-Hands/issues/147) | Beneficiary-safe request list/detail, separate needs, assigned portions, remaining work and allowed history; loading/empty/concealed/expired/denied/unavailable states; own-record success and unrelated-record denial tests. |
| [P2-MOB-07 #158](https://github.com/Bola-j/Helping-Hands/issues/158) | Review beneficiary screens for accessibility and Arabic/RTL behavior, with actual platform coverage and issues recorded. |
| [P2-MOB-08 #159](https://github.com/Bola-j/Helping-Hands/issues/159) | Align beneficiary and third-party Flutter requirements and models with the agreed API projections and Phase 2 flows. |
| [P2-MOB-09 #211](https://github.com/Bola-j/Helping-Hands/issues/211) | Apply the approved Helping Hands logo, fonts, colors, iconography and launch assets consistently across Android and iOS. |

Product decision update: third-party requester #142 is in the Phase 2 Flutter scope and is now labeled and scheduled on Project #5 under the client/foundation milestone. Mobile brand alignment is tracked in #211. Charity capacity #143 and charity referral/outcome #144 are closed as not planned for Flutter because charities use the web. Web redesign approval is the Phase 2 entry gate in #209; apply the approved redesign under #210. Responsive issue #141 does not replace the redesign.

## Definition of a reviewable handoff

The [mobile Scrum plan](mobile-app-scrum-plan.md) includes Phase 1 bootstrap, beneficiary account, sign-in, list, single-need, CI and demo tickets #151–#157, and Phase 2 third-party requester, beneficiary, accessibility, model, CI and brand tickets #142, #145–#147, #158–#159 and #211. Charity workflows remain on the web.

- Link actual contributor branches, commits and PRs to the relevant issue. An assignee is not proof of authorship.
- Demonstrate the observable success path plus meaningful invalid-input, expired-session, authorization/ownership and dependency-failure paths.
- Exercise both Android and iOS where the ticket requires it; name tested simulators/devices and explicitly state platform coverage that could not be run.
- Use API-authorized projections and server authorization; never rely on hidden UI alone to protect records or evidence.
- Use fictional isolated accounts and data. Do not place real participant details, credentials, signing material or private evidence in source, logs or public app storage.
- Keep Phase 2 features behind their dependencies and refined sprint scope. Do not describe them as shipped because their API or ticket exists.

## Evidence boundary

This report was updated from the repository and GitHub issues/projects on 23 November 2026. No Flutter or device workflow was executed while preparing it. Consult live GitHub issue/project state before treating statuses or assignments as current.
