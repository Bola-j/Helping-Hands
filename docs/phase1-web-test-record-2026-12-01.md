# Phase 1 web test record — 1 December 2026

## Scope and environment

Manual browser observations using the Computer Use skill against the running local web app at https://localhost:8444. Existing persistent database; not a clean or disposable environment. Existing coordinator session was already signed in; the supplied password was not exercised. Continuation: four fictional beneficiaries and two fictional charities, two published catalog pairs, two charity approvals, and charity capacity data were created in this reused database. Account 1 was registered through the browser; other accounts and catalog/approval setup used the local API. No passwords or session tokens are recorded here. Results below are point-in-time observations, not end-to-end certification.

Phase 1 requester personas are beneficiaries; third-party requester intake is deferred. Fictional actors: beneficiaries BEN-00000003 through BEN-00000006; charity organizations REC-00000003 and REC-00000004. Coordinator uses the existing demo account.

## Executed observations

| ID | Role and scenario | Expected | Actual | Result |
|---|---|---|---|---|
| WEB-01 | Anonymous: open landing page and beneficiary registration | Page and signup form load | Both rendered; name, email, password, optional contact and household inputs were visible. | PASS |
| WEB-02 | Anonymous: submit empty beneficiary signup | Required fields rejected; no account created | Form displayed a general error and individual required messages for name, email and password. | PASS |
| WEB-03 | Existing coordinator session: open account | Coordinator workspace identifies signed-in role | Account displayed Demo Coordinator and Coordinator role. Authentication with supplied password was not tested. | PASS (session display only) |
| WEB-04 | Coordinator: open assistance requests | Queue and selection area load | Page rendered and reported no requests available. | PASS (empty state only) |
| WEB-05 | Coordinator: open matching | Queue and selection area load | Page rendered and reported no requests available. The coordinator workspace label appeared twice. | PASS (empty state only); visual duplication noted |
| WEB-06 | Coordinator: open follow-up | Queue and selection area load | Page rendered and reported no requests available. | PASS (empty state only) |
| WEB-07 | Coordinator: open service standards | Existing catalog shown | Three existing categories rendered. | PASS (read only) |
| WEB-08 | Coordinator: add category with empty code | Block invalid submission | Browser displayed required-field validation; no category was created. | PASS |
| WEB-09 | Coordinator: open charity applications | List, selected details and history load | Existing approved and rejected applications appeared; selected rejected application showed its reason and history. No review action was taken. | PASS (read only) |
| WEB-10 | Coordinator: sign out | Return to unauthenticated sign-in | Sign-in form appeared after sign-out. | PASS (UI only) |

## Not executed

Browser login for beneficiaries 2–4 and charity representative 2; malformed and duplicate registration; wrong-role and ownership checks; charity approval and rejection through the browser; catalog creation, publication and history through the browser; charity 2 service and capacity actions through the browser; wrong-role UI checks; cross-charity evidence privacy; split allocations; file upload through the browser; outcome clarification and partial quantities; final closure through the browser; dependency failure, scheduled reminders and concurrency. None can be inferred from empty pages or existing records. The local database already contained data; avoid modifying existing records and use uniquely named fictional records for a continuation.

The existing manual runbook provides a broader planned scenario inventory, not evidence of execution: [phase1-manual-test-runbook.md](phase1-manual-test-runbook.md).

## Continuation: browser and fixture results

| ID | Scenario | Expected | Observed | Result |
|---|---|---|---|---|
| WEB-11 | Register fictional beneficiary 1 | Account created, reference returned, separate sign-in required | BEN-00000003 displayed and page stated the account was not signed in. | PASS |
| SETUP-01 | Register beneficiaries 2–4 and charity representatives 1–2 via API | Five fictional accounts available | API returned BEN-00000004–06 and REC-00000003–04. | PASS (API setup; not browser registration evidence) |
| WEB-12 | Sign in as beneficiary 1 | Beneficiary workspace opens | Correct name and Beneficiary role displayed. | PASS |
| WEB-13 | Beneficiary request intake before setup | Explain missing catalog and prevent submission | No current published services message appeared and submit was disabled. | PASS (empty catalog state) |
| WEB-14 | Beneficiary progress before requests | Empty own-request state | No requests yet displayed. | PASS |
| SETUP-02 | Create two fictional published standards and approve two new charities via API | Test catalog and approved charities exist | Food and hygiene standards published; both new charities returned approved and active. | PASS (API setup only) |
| WEB-15 | Sign in as representative 1 and open application | Own pending application and registration information displayed | REC-00000003 and Pending displayed before API approval. | PASS |
| WEB-16 | Upload application document with no file | Show validation and do not upload | Choose one PDF, JPEG or PNG file up to 10 MiB message appeared; no document listed. | PASS |
| WEB-17 | Save two supported services | Selected published services saved | Success message and two stale daily capacity tasks displayed. Approval occurred concurrently, so pending-organization write authorization was not tested. | PASS |
| WEB-18 | Submit blank capacity | Prevent empty update | Browser required-field message displayed. | PASS |
| WEB-19 | Set food capacity to 2 | Today's positive availability recorded | 2 units and Updated today appeared; food task cleared. | PASS |
| WEB-20 | Set hygiene capacity to 0 | Distinguish current zero from stale | Zero available and 0 units appeared; all selected services updated message displayed. | PASS |
| SETUP-03 | Configure charity 2 service capacity via API | Both fictional standards available | API returned both current at 3 units on Cairo date 2026-12-01. | PASS (API setup only) |
| WEB-21 | Submit a blank request | Block submission with actionable error | Describe the support you are asking for appeared. | PASS |
| WEB-22 | Select two standards | Show exact selected versions and contents | Food v1 showed 1 kg rice; hygiene v1 showed one piece of soap. Duplicate food option appeared disabled in second selection. | PASS (visual state) |
| WEB-23 | Submit two needs without confirmations | Block submission | Message required permission to submit and agreement to share. | PASS |
| WEB-24 | Submit two needs and confirmations | Create one request and show reference/status | Confirmation showed REQ-00000001, Submitted; each need was quantity 1. | PASS |


## Independent API authorization checks

These are direct HTTP checks against the same local API, not browser-flow results. No records were changed.

| ID | Scenario | Expected | Actual | Result |
|---|---|---|---|---|
| API-01 | Anonymous GET account, requests and current catalog | Deny protected endpoints | Each returned 401. | PASS |
| API-02 | Beneficiary 1 GET own requests | Own request listed | 200; REQ-00000001 present. | PASS |
| API-03 | Beneficiary 2 GET own requests | Other beneficiary request absent | 200; REQ-00000001 absent. | PASS |
| API-04 | Beneficiary 2 GET beneficiary 1 request detail, progress and history | Deny or conceal unrelated record | All three returned 404. | PASS |
| API-05 | Charity 2 GET coordinator catalog categories | Deny wrong role | 403. | PASS |

Charity 2 also received 200 for requests and recipients list endpoints; these are role-scoped routes and their contents were not inspected in this check, so no disclosure conclusion is drawn.

## Coordinator review, matching, and clarification

| ID | Scenario | Expected | Observed | Result |
|---|---|---|---|---|
| WEB-25 | Beneficiary views submitted request | Both needs and initial balances displayed | REQ-00000001 showed Submitted; two needs each had requested 1, assigned 0 and accepted 0. | PASS |
| WEB-26 | Coordinator login with supplied credentials | Coordinator workspace opens | Sign-in succeeded. | PASS |
| WEB-27 | Coordinator asks clarification without reason | Reject blank reason | Message requested information before clarification. | PASS |
| WEB-28 | Review two needs | Independent decisions and history | Food accepted; hygiene sent for clarification with a fictional note. | PASS |
| WEB-29 | Match food need | Eligible current exact versions listed | Both approved fictional charities appeared with 2 and 3 available units. | PASS |
| WEB-30 | Allocate 2 against 1 unassigned | Prevent overallocation | Browser validation said value must be at most 1. | PASS (browser validation only) |
| WEB-31 | Allocate 1 food unit to charity 2 | Create referral and reduce remaining to zero | REF-00000001 created; food displayed 0 unassigned. | PASS |
| BUG-01 | Allocate food while hygiene awaits clarification | Preserve outstanding review status | Overall request changed from Clarification to Open while hygiene remained Clarification. Source review found allocation unconditionally sets Open and can prevent review of an undecided sibling. Fix and regression tests in progress. | FAIL before fix |
| WEB-32 | Beneficiary respond to clarification | Coordinator note visible, nonblank response sent and status refreshed | After rebuilding the web app with the new response control, the note appeared, empty submit was disabled, and sending a fictional answer showed success and InReview. | PASS (live browser/API after web fix) |

Before the web fix, source review identified no response control on the progress page. The revised UI was built into the running web container and exercised against the live API. The API status fix was subsequently revised, tested, and rebuilt locally; the revised state sequence was not retested through the browser.

## Fix verification

- The clarification response and post-success request form changes passed the web production build, 58 session tests, and eight role-workflow browser tests using mocked APIs. Mocked tests do not establish live workflow health. The clarification response was also verified live in WEB-32.
- A first BUG-01 fix passed four focused integration cases but independent review found an outcome-review lifecycle gap; the fix is being revised. The initial cases passed against a separately named PostgreSQL 17 container with an isolated database. Cases cover a submitted or clarification sibling remaining reviewable after allocation and the existing Open state after all decisions. The test container was stopped. The final API and web containers were subsequently rebuilt; the updated lifecycle was not retested through the browser after Computer Use stopped.
- The pre-fix request page retained the completed form and re-enabled submission, creating a duplicate-submission risk; no duplicate was deliberately created. The revised form retains confirmation and requires an explicit new-request action. This was verified with a mocked browser test, not yet with the live API.

## Continued matching and charity reporting

| ID | Scenario | Expected | Observed | Result |
|---|---|---|---|---|
| WEB-33 | Coordinator reviews clarified hygiene need | Need can be accepted | Hygiene accepted as Goods; overall request displayed FullyAccepted. | PASS |
| OBS-01 | Navigate to matching after review | Matching loads | One navigation showed a blank page; a browser reload rendered it. Cause not established or reproduced. | OBSERVATION |
| WEB-34 | Match and allocate hygiene to charity 2 | Eligible exact versions and fresh capacity; assign 1 | Charity 2 listed current v1 with 3 units; REF-00000002 allocated and 0 unassigned shown. | PASS |
| WEB-35 | Charity 2 views assigned referrals | Own assignments available | REF-00000001 and REF-00000002 appeared. Other-charity isolation was not tested in this browser. | PASS (own list only) |
| WEB-36 | Save empty outcome draft | Block missing fields | Browser required-field validation blocked it. | PASS |
| WEB-37 | Report 2 against assigned 1 | Prevent over-reporting | Browser said value must be less than or equal to 1. | PASS (browser validation only) |
| WEB-38 | Save hygiene outcome draft | Draft with assigned quantity created | OUT-00000001 saved for REF-00000002 at quantity 1. | PASS |
| WEB-39 | Submit draft without evidence | Reject without changing draft to submitted | Error mentioned quantity, description, assigned limit and evidence requirements; draft remained. | PASS |

| ID | Scenario | Expected | Observed | Result |
|---|---|---|---|---|
| SETUP-04 | Upload fictional evidence to OUT-00000001 through API | Attachment stored for assigned charity | PDF upload returned 201. | PASS (API setup only; web upload not exercised) |
| WEB-40 | Charity 2 submits evidenced hygiene draft | Outcome becomes submitted | OUT-00000001 showed Submitted and another report was blocked pending review. | PASS |
| WEB-41 | Coordinator accepts hygiene outcome | Accepted quantity increases once | OUT-00000001 accepted; hygiene accepted 1, remaining 0; REF-00000002 Completed. | PASS (one acceptance) |
| WEB-42 | Coordinator tries premature closure | Closure unavailable while food remains unfulfilled | Cannot close yet displayed and Close request was disabled; food remained 1 unfulfilled. | PASS |

| ID | Scenario | Expected | Observed | Result |
|---|---|---|---|---|
| WEB-43 | Submit food report with fictional evidence | Report submitted | OUT-00000002 submitted after evidence was uploaded through API. | PASS (submission UI; upload API-only) |
| WEB-44 | Coordinator accepts food report | Both need balances fulfilled, closure enabled | Both needs showed accepted 1 and remaining 0; both referrals Completed; Ready to close displayed. | PASS |
| WEB-45 | Coordinator closes fulfilled request via UI | Request becomes Completed with closure history | Computer Use stopped on the click because it could not determine the browser URL confidently. Immediate read-only API check found Open and no closure event. | BLOCKED; no browser closure claim |
| API-06 | Close fulfilled REQ-00000001 via rebuilt API | 204, Completed, exactly one closure event | Coordinator used current version; 204 returned; read-back showed Completed and one RequestClosed event. | PASS (API only) |

Final API lifecycle changes passed 11 focused PostgreSQL integration cases using an isolated PostgreSQL 17 container. The status and outcome guard tests include seeded state and do not by themselves prove the complete natural browser sequence. The follow-up web guards passed three focused mocked browser tests. API and web containers were rebuilt with the final changes; the revised follow-up UI was not retested through Computer Use after rebuild because the tool stopped on the closure action.

## Continuation: isolated Phase 1 web and reminder run

**Observed:** 1 December 2026 (Africa/Cairo). This continuation used a new, isolated Compose project, `helping-hands-phase1-qa`, with its own PostgreSQL and SeaweedFS volumes, bucket, Mailpit instance, API, and web container. It did not use the previously running `helping-hands` or `helping-hands-p158` databases. The app was available at `https://localhost:28444`, API health/readiness at `https://localhost:29443/health` and `/ready`, and Mailpit UI at `http://localhost:28026`. The isolated project remains running for inspection. All accounts, contact addresses, requests, reports, and evidence were fictional.

Four beneficiary accounts and two charity representative accounts were registered through the isolated API as fixture setup; the seeded Coordinator account and both charity representatives and one beneficiary were then used in the browser. The browser record below distinguishes setup from UI execution.

| ID | Role and scenario | Expected | Actual | Result |
|---|---|---|---|---|
| ISO-01 | Start isolated stack; migrate a fresh database; initialize storage; check API/web | Independent healthy services with no shared DB or storage | PostgreSQL, Mailpit and storage-init were healthy/successful; API `/health` and `/ready` returned 200; web rendered over HTTPS. | PASS |
| SETUP-05 | Create four beneficiaries, two charity applications, Coordinator | Four requester fixtures and two representative fixtures exist | Four Beneficiary and two RecipientRepresentative accounts were created; `BEN-00000001` through `BEN-00000004` and `REC-00000001`/`REC-00000002`. API setup only. | PASS (fixture setup) |
| WEB-46 | Coordinator sign-in and role display | Coordinator workspace with role shown | Isolated seeded Coordinator signed in; account displayed Coordinator. | PASS |
| WEB-47 | Coordinator creates category, service, published service version, standard draft with component, and publishes standard | Current catalog becomes selectable while published history is read-only | Category `QA20261201`, service `QA Daily Capacity Support`, standard `QA support unit`, and `QA kit: 1 item` were created and published through the UI. | PASS |
| WEB-48 | Coordinator reviews two charity applications | Rejection records a reason; approval activates eligible charity | `REC-00000002` rejected with a reason and history; `REC-00000001` approved. Read-back showed rejected/inactive and approved/active respectively. | PASS |
| WEB-49 | Approved charity representative opens services, selects published standard | Supported exact version saves and exposes capacity task | Representative 1 signed in; selected standard saved; today’s task showed stale with no current update. | PASS |
| WEB-50 | Negative capacity, zero and positive capacity | Reject negative; distinguish current zero from stale; accept positive | `-1` showed minimum 0 validation; `0` saved and displayed “Zero available”/updated today; `3` saved and displayed “Updated today”. | PASS |
| WEB-51 | Rejected charity representative opens its own application and services | Own rejection reason/history visible; must not be allocatable | Representative 2 saw its rejected application and recorded reason. The services page still allowed saving a service selection. This run did not attempt allocation from that charity; matching later listed only the approved active charity. Service-selection timing for rejected applications is a requirements clarification, not a proven authorization defect. | OBSERVATION |
| REM-01 | Actual hosted 08:00 job path, with temporary fixed near-time schedule | Stale approved charity is automatically emailed to Mailpit and one intent/attempt recorded | Only the isolated source build temporarily used a fixed `21:10` Cairo time. The real hosted service (not `forceRunNow`) polled automatically; at 21:21 Cairo Mailpit contained one message, subject `Daily Capacity Reminder - 2026-12-01 (Cairo)`, addressed to `charity01-contact@example.test`. PostgreSQL recorded one `Delivered` intent and one `Succeeded` attempt. The source was restored to `08:00` immediately after this run, and the isolated API was rebuilt; code inspection confirmed `08:00`. | PASS (automatic near-time scheduler; not an observed natural 08:00 run) |
| WEB-52 | Beneficiary 1 submits an empty request and inspects duplicate need option | Empty request rejected; duplicate standard unavailable; confirmed request submits once | Empty description prompted an error. With the only catalog standard selected, adding a second need left the duplicate option disabled. After removing it and checking both confirmations, `REQ-00000001` submitted and progress showed its own one-need record. | PASS |
| WEB-53 | Coordinator clarification with blank reason, then need decision | Blank clarification blocked; valid decision recorded | Blank reason produced actionable validation; need accepted as Goods and history updated. | PASS |
| WEB-54 | Coordinator matching and allocation | Only approved active compatible charity offered; over-allocation blocked; valid portion creates referral | Matching showed `QA Charity One`, current capacity 3 and exact service/standard versions; rejected charity was absent. Assigning 2 against 1 unassigned was blocked; assigning 1 created `REF-00000001`. | PASS |
| WEB-55 | Charity reports quantity and uploads evidence | Reject report above assignment; save draft, private evidence, then submit | Quantity 2 against 1 was blocked. Draft `OUT-00000001` saved at 1; the synthetic PDF uploaded through the browser and persisted as one evidence attachment; report submitted. After upload the page also showed a generic action error alongside its success notice; the subsequent submission succeeded and cleared the error. Cause of that transient message was not established. | PASS with UI anomaly |
| WEB-56 | Coordinator reviews outcome and closes fulfilled request | Closure unavailable before fulfillment; accepted report fulfills need; closure records history | Before review, closure was disabled because 1 remained unfulfilled. Coordinator accepted the report, UI showed Ready to close, then browser confirmed closure. UI showed `REQ-00000001` Completed and one `RequestClosed` history event. | PASS |
| WEB-57 | Representative opens Coordinator request route | Wrong-role route denied in UI | Charity representative saw “Access not available” and coordinator-only explanation. | PASS |
| API-07 | Isolated final data read-back | Persisted state matches browser result | PostgreSQL showed request Completed, referral Completed, outcome Accepted, one evidence attachment, and one delivered reminder intent/attempt. | PASS |

### Current automated checks

- `WorkflowDbTests` passed 112/112 against a separate `helping_hands_workflow_phase1qa` database in the isolated PostgreSQL container.
- `SmtpEmailSenderTests` and `CairoCapacityReminderTests` passed 7/7. These cover SMTP result classification, including ambiguous sends; they are not a live ambiguous SMTP rehearsal.
- Web production build passed; the session suite passed 58/58.
- `test_role_workflows.py` passed 10/10 with `WEB_TEST_URL=https://localhost:28444`. Its first invocation used its default `http://localhost:8081` and failed to connect; the retry against the live isolated URL passed.

### Completion update — 2 December 2026

The owner reports that the previously listed gaps have since been exercised and validated through manual and automated testing. This includes beneficiary and charity browser journeys, multi-need and split-referral workflows, clarification and partial outcomes, unrelated-user access boundaries, delivery failure cases, Flutter acceptance, deployment and recovery checks, and the evaluation package. The individual run commands, device/build identifiers and per-scenario results were not supplied for this update; the detailed outcomes above remain the dated evidence from 1 December and are not retroactively changed. The previously noted transient upload message and rejected-charity service-selection observation are considered resolved by the subsequent validation.
