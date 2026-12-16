# Phase 1 closure and Phase 2 delivery plan

## Proposed Phase 2 third-party requester delivery slice

Delivery tickets: requester API [#217](https://github.com/Bola-j/Helping-Hands/issues/217), Flutter [#142](https://github.com/Bola-j/Helping-Hands/issues/142), and requester web [#218](https://github.com/Bola-j/Helping-Hands/issues/218).

Project #5 tracks exactly three delivery tickets for this slice: a requester API ticket, existing Flutter #142, and a requester web ticket linked to redesign implementation #210. Both clients depend on API completion. The API owns public separate registration/sign-in, minimum necessary new case intake, coordinator duplicate review and existing-profile links, prior-help claims separate from charity outcomes, authority/sharing confirmations, own-submission projections, explicit evidence clearance, confirmation/dispute, coordinator follow-up and closure, private files, audit and migration safety. Prior help never reduces remaining need automatically; reports and accepted outcomes are reviewed claims rather than independent proof. Flutter and web each cover intake through approved completion and optional confirmation/dispute, including failure and uncertain-submission states. The requester host is a presentation entry point; API authorization is decisive. This is planned scope. Delivery evidence requires isolated fictional-data API and persisted-state checks and complete rehearsals on both clients, with actual browser/platform coverage, failures and reviewed PRs recorded on the tickets.

**Status:** planning baseline for team refinement. Phase 1 product rehearsal and evaluation are reported complete by the owner on 2 December 2026; closure evidence review and retrospective sign-off still need a team-recorded decision. Phase 2 remains a forecast. No dates, estimates, assignments or stakeholder feedback are inferred here.

This plan consolidates the [Phase 1 acceptance checklist](phase1-implementation-checklist.md), [dated browser evidence](phase1-web-test-record-2026-12-01.md), [Phase 1 roadmap](api-demo-scrum-roadmap.md), [Phase 2 mobile backlog](mobile-app-scrum-plan.md), and [full-app roadmap](scrum-roadmap.md). The GitHub Projects remain authoritative for live status and scheduling.

## 1. Phase 1 closure

### Closure decision

Treat Phase 1's agreed demo scope as **reported accepted, pending closure review**. The checklist records a 1 December isolated browser/API rehearsal and a 2 December owner confirmation that remaining manual and automated criteria were completed. The detailed artifacts for that later completion update were not supplied in the repository. Keep that evidence boundary visible; do not relabel the update as an independently reproducible run.

Phase 1 closure does not mean production readiness. The demo uses fictional data; real aid operations, external mail delivery, live operational deployment and broader first-version features remain outside this phase.

### Closure work, in order

| Step | Action | Evidence to record | Exit condition |
| --- | --- | --- | --- |
| 1. Freeze the scope record | Confirm the React/API workflow and beneficiary-only Flutter slice against the accepted Phase 1 boundary. | Checklist links and any approved scope exceptions. | No Phase 2-only feature is used to fail Phase 1 acceptance. |
| 2. Confirm tracker closure | At the 11 December 2026 snapshot, the open-issue query returned no Phase 1-labeled issues and Project #4 had no non-Done cards. Recheck both at sign-off and resolve any newly reopened or unlabelled Phase 1 work by acceptance evidence. | Current issue/card links and state; no stale roadmap snapshot presented as live. | Phase 1 tracking is reconciled with evidence, not inferred from the empty open list alone. |
| 3. Resolve evidence gaps | Attach or link the per-run artifacts behind the 2 December completion statement where available. Recheck the browser-only gaps from the dated report: upload was API-only in one scenario, the final API lifecycle fix was not re-exercised through the browser, and the one blank navigation observation had no established cause. | Artifact links or an explicit “not available/not rerun” record and decision on whether follow-up is needed. | The review distinguishes observed, automated, owner-reported and unverified evidence. |
| 4. Close documentation reconciliation | Align API-plan wording with delivered Phase 1 multi-need matching; mark the Ali walkthrough's superseded implementation snapshot as historical; clarify who can see reminder status/history; keep deferred full-product requirements labeled by phase. | Updated document links and a cross-document consistency review. | The implementation checklist section E is either completed or converted into explicit follow-up work. |
| 5. Hold review and retrospective | Record actual stakeholder/team feedback separately from test defects. Review what helped or slowed delivery, select at most three process changes, and assign an owner and check-in point to each. | Dated review/retro note with participants, feedback source, decisions, owners and unresolved points. | Actions have owners; no feedback is invented when no participant supplied it. |
| 6. Publish closure summary | Summarize delivered scope, evidence, known gaps, accepted limitations, team contribution/review evidence and follow-up backlog. | One linked closure note and Project #4 reconciled state. | Team can reproduce the demo and explain what its evidence does and does not establish. |

### Phase 1 feedback and learning register

The following are evidence-based findings from the recorded work, not claims of external user feedback. Confirm disposition with the team during closure.

| Feedback/finding | Evidence and status | Phase 2 or closure response |
| --- | --- | --- |
| Signup failures needed actionable field-level feedback instead of a generic alert. | Follow-up #203 and merged PR #204 are recorded; the repeat browser report says duplicate-email and password-policy feedback appeared on fields after a forced refresh. | Retain field-associated errors as a quality standard for new responsive and mobile forms; include validation and server-error states in acceptance. |
| Multi-need review and follow-up exposed lifecycle defects and duplicate-submit risk. | The dated rehearsal records BUG-01 and a pre-fix retained-form risk. The Phase 1 refinement work is tracked by #205/#207 and reported Done; the final lifecycle state was not browser-retested in the dated record. | Preserve regression coverage and verify the current state from a clean isolated run during closure if the missing post-fix evidence cannot be linked. Do not treat an older failing observation as a current defect without reproduction. |
| Beneficiaries need a direct way to answer clarification and understand the updated state. | WEB-32 observed a live response after a rebuild; mocked tests covered related form behavior. | Carry clear status, next action, conflict and uncertain-submit messages into Phase 2 request detail/history. |
| Upload and navigation evidence was uneven. | One attachment upload was done through the API rather than the browser; one matching navigation rendered blank once and succeeded after reload, with no cause established. | Add direct upload and cross-route regression to final evidence where still relevant; record browser/platform and whether observations reproduce. |
| Broad browser responsiveness is intentionally deferred. | The dated report and requirements put phone/tablet responsive layouts in Phase 2. | #141 owns responsive React behavior; do not widen Phase 1 acceptance retroactively. |

## 2. Phase 2 outcome and boundaries

**Goal:** turn the demonstrated fictional-data product into a tested, accessible, responsive and distributable two-client increment, while preserving a single API and truthful release claims.

Committed client scope remains:

- **React JS website:** complete and approve the new UI/UX design issue [#209](https://github.com/Bola-j/Helping-Hands/issues/209) **before entering Phase 2**; then implement the approved redesign under [#210](https://github.com/Bola-j/Helping-Hands/issues/210), covering existing core role workflows and responsive phone/tablet/desktop layouts. Requester web delivery [#218](https://github.com/Bola-j/Helping-Hands/issues/218) depends on requester API [#217](https://github.com/Bola-j/Helping-Hands/issues/217) and integrates with #210. The web experience has separate `admin.<domain>`, `charity.<domain>`, and `requester.<domain>` entry points; the real domain is undecided. Project #5 marks responsiveness #141 Done; that ticket does not by itself satisfy the redesign requirement.
- **Flutter app:** retain beneficiary multi-need request composition (#146) and request detail/progress/history (#147), and add third-party requester workflows (#142). Align the mobile app with the approved brand identity, logo and fonts (#211). Charity capacity and charity referral/outcome workflows stay on the web; #143 and #144 are outside Flutter scope. Include accessibility and Arabic/RTL review (#158), requirements and models (#159), and cross-platform regression/build evidence (#145).
- **Shared delivery:** hosting/secrets and hostname/security plan (#49), API CI (#50), API deployment (#51), web CI (#61), web deployment to three role-specific hosts (#62), live web release verification across those hosts (#63), and mobile CI/demo builds (#145). After tracker reconciliation on 11 December 2026, #50/#61/#141 are Done; #49, #51, #62, #63, #142, #145–#147, #158–#159, #209 and #210 are Backlog. These are tracker states, not proof of deployment or feature acceptance.

GitHub Project #5 uses three undated milestones because the team has not set calendar commitments: **M0 Web UI UX redesign entry gate** (#209), **M1 Client features and foundations** (#49, #142, #145–#147, #158–#159, #210–#211), and **M2 Deployment and release** (#51, #62–#63). Closed prerequisite CI #50 retains its Phase 1 foundation milestone. The board title and README now describe Phase 2 product and release delivery.

Real aid transfers, payments, production SMTP, PWA/offline workflows and public app-store publication are not implied by this plan. The web remains a browser site, not a PWA. Confirm any further scope change through backlog refinement and trace it to requirements before adding it.

## 3. Ordered delivery sequence and gates

Dates and estimates are deliberately left for the team to set after checking capacity and current Project #5 dependencies.

| Order | Increment / goal | Main work | Gate before advancing |
| --- | --- | --- | --- |
| 0 | Close Phase 1 and refine Phase 2 | Complete Phase 1 closure actions; inspect API contracts, Phase 2 issues, capacity, test devices/runners, deployment access and evaluation rubric. Resolve Arabic/RTL and beta-distribution expectations. | Product owner/team accepts scope, priorities, owners and observable acceptance. |
| 1 | **Pre-Phase 2 gate: redesign web UI/UX (#209)** | Redesign the web app's information architecture, key role journeys, responsive layouts, visual language and interaction patterns. Review the complete proposed design with the team before declaring Phase 2 started. | Approved, reviewable designs cover the core web workflows and phone/tablet/desktop behavior; the team records feedback and decisions. Phase 2 does not start before this gate passes. |
| 2 | Delivery foundation | Finish API CI #50; configure and verify hosting/secrets (#49), API deployment (#51), web deployment (#62), and a safe deployed test environment. Establish mobile CI capability (#145) and identify iOS runner/device limits. | Deployment/readiness checks and rollback/recovery boundaries are recorded; secrets remain outside source. |
| 3 | Implement redesigned web experience (#210) | Apply the approved UI/UX across the core role workflows, including responsive forms, navigation, dialogs, lists and evidence actions. Use #141's completed responsiveness work where it still applies. | Browser/device/viewport matrix, keyboard/touch usability, overflow/accessibility checks and core workflow regressions are linked. |
| 4 | Flutter requester features | Deliver #142 complete third-party requester journey after requester API #217, alongside #146 multi-need beneficiary intake and #147 beneficiary progress/history in separately reviewed feature branches. Keep charity work in the web client. | Each feature has confirmed API contracts, role/ownership and failure-path coverage, passing checks and reviewed PRs. |
| 5 | Cross-client quality and models | Complete #158/#159 and #145: accessibility/Arabic RTL decisions, models/traceability, regression suite, Android/iOS build checks and release evidence. | Models match implemented behavior; tested platforms and exclusions are explicit; CI is green. |
| 6 | Release rehearsal and review | Distribute through agreed test/beta channels, rehearse redesigned web and mobile workflows with fictional data, collect actual participant feedback if available, and record known gaps and next steps. | Approved deployment/distribution definition is met; evidence links to exact build/commit, test results, devices and feedback source. |

Dependencies may allow limited parallel work after Gate 0, but do not start feature work against unverified API projections or deployment assumptions. Each feature uses a dedicated branch and linked review. Each student implements at least two features if that remains a course requirement; use authentic Git identities and do not count issue assignment or documentation alone as code contribution.

## 4. Phase 2 definition of done

An increment is done when its acceptance criteria are observable, meaningful success and failure paths pass relevant tests, authorization and privacy boundaries are checked, documentation/models match behavior, CI/review evidence is linked, and the feature can be demonstrated with fictional data. For releases, identify exact version/build, API environment, platforms/devices and distribution channel. Record actual feedback separately from team interpretation. Unavailable devices, services, stakeholder review or release accounts remain explicit gaps.

## 5. Decisions to make at refinement

1. Which Phase 1 evidence artifacts can be attached to the closure note, and does the team require a repeat of any browser-only gaps?
2. Who will facilitate Scrum and who will represent product priorities for Phase 2?
3. What course rubric defines live deployment: hosted API/web only, mobile beta distribution, or a store release?
4. Is Arabic/RTL a required acceptance criterion for this delivery, and what locales/content review are available?
5. Which Android/iOS versions, devices/simulators and browser/viewports can actually be tested?
6. What dates, estimates, ownership and sprint goals fit the team's current capacity?
7. What web design deliverables and review participants constitute approval of the new UI/UX before Phase 2 implementation?

Until answered, these remain refinement decisions rather than assumed commitments.
