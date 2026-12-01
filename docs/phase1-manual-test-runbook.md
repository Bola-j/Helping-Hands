# Phase 1 manual test runbook

Use this runbook with the fictional-data Docker setup in the [README](../README.md). It covers the Phase 1 React website and API workflow. The Flutter beneficiary slice has a separate section because it supports a smaller journey. Record actual outcomes; the steps below are a plan, not evidence that any step passed.

## 1. Prepare the rehearsal

1. Start Docker Desktop and confirm `docker info` returns successfully.
2. From the repository root, follow the README local setup: prepare `.env` without overwriting an existing file, create/trust the local certificate, start PostgreSQL, storage and Mailpit, apply migrations, seed the coordinator, then start API and web.
3. Confirm `docker compose ps -a` shows healthy PostgreSQL, Mailpit and storage, successful `storage-init`, and running API/web. Visit `https://localhost:8443/health`, `https://localhost:8443/ready`, and `https://localhost:8444`. Resolve certificate trust problems; do not bypass TLS warnings.
4. Sign in as `coordinator@example.test`; get its password from `.local/demo-coordinator-credentials.txt` unless you explicitly configured one in `.env`.
5. In Mailpit at `http://localhost:8025`, use the local SMTP credentials from `.env` if prompted. This is a local catcher, not an external mailbox.
6. Use only fictional names and unique `example.test` account emails. Keep a private rehearsal log with date/time (Africa/Cairo), browser, account role, references, expected/actual result, screenshot or short note, and defect ID. Do not record passwords, cookies, antiforgery tokens, or real personal data.
7. Keep one Coordinator tab and separate browser profiles/incognito windows for beneficiary and each charity representative. Log out between roles if separate profiles are unavailable. Do not use an Administrator for ordinary Coordinator checks.

## 2. Record the baseline

- [ ] Capture `docker compose ps -a`, health/readiness HTTP results, web landing page and browser/version.
- [ ] Record current fictional database state. If this is a reused local database, do not assume lists are empty; identify your new records by their generated references.
- [ ] Create a test ledger for these fictional actors: Coordinator; Beneficiary A; Charity Representative A; Charity Representative B; optionally Beneficiary B as an unrelated-account control.
- [ ] Confirm which roles can open each workspace. Pages should show a sign-in prompt when anonymous and an access-denied state for an authenticated wrong role. A hidden link is not sufficient proof of API authorization.

## 3. Accounts, login and session error handling

### Beneficiary signup and login

1. Open `/register/beneficiary`; submit empty form and record field-specific required errors.
2. Enter malformed email and a weak password; verify actionable errors and no account-created confirmation.
3. Register Beneficiary A with a unique email, fictional name and optional contact note. Record returned `BEN` reference. Confirm registration does not sign the user in.
4. Attempt another signup with the same email (case variation if convenient); expect a duplicate-account error and no second profile.
5. Open `/login`; submit malformed email, then a valid email with wrong password. Expect an inline error and remain signed out.
6. Sign in correctly; verify the expected account name/role and sign out. Sign back in for the request flow.

### Charity signup and login

1. Open `/register/charity`; submit empty/invalid fields and record errors, especially account email, organization contact email and password.
2. Register Charity A with unique fictional representative email, organization email and name. Record the `REC` reference. Confirm the application is pending and registration leaves the user signed out.
3. Try to log in with wrong credentials, then the correct ones. Confirm a pending representative can see their own application but cannot manage active services or receive referrals.
4. Register Charity B similarly. Use a different account and organization contact email.

### Session/error checks

- [ ] Open a protected workspace while signed out; verify a sign-in prompt, not empty/private data.
- [ ] As Beneficiary A, try coordinator and charity routes. Expect role denial, and verify the API does not disclose records.
- [ ] As an unrelated beneficiary or representative, try opening a known other record/evidence link only in this isolated test. Expect denial or concealed not-found; no private details should render.
- [ ] For expired-session behavior, use a dedicated disposable browser profile and wait for/expire the local cookie or clear that profile's site cookies, then submit an action. Expect sign-in/session-expired handling and no false success. Do not copy or inspect cookie values.
- [ ] If an API action becomes unavailable, record the visible unavailable/network message; do not repeatedly resubmit a create action until you check the list for an uncertain prior success.

## 4. Charity application review and document storage

1. As Charity A, open `/charity/application`; verify pending status and application reference.
2. Upload a small fictional PDF. Confirm it appears in application documents after refresh.
3. Try one unsupported file (e.g. `.txt`) and one oversized file only if a safe local fixture is available. Expect validation before success. For server signature validation, a renamed non-PDF file should be rejected; do not upload sensitive documents.
4. As Coordinator, open `/coordinator/applications`, select Charity A, inspect metadata and open/download its private PDF.
5. Attempt to approve without required supporting registration information/document; expect rejection/validation. Then approve Charity A after the required application information is present. Record decision/history.
6. Reject Charity B with an empty reason; expect the action blocked. Enter a fictional reason and reject. Verify its status/history and that it cannot receive referrals.
7. As a different beneficiary or charity account, try Charity A's document content URL in the same isolated environment; expect access denial/concealment.

## 5. Coordinator service standards and version history

1. As Coordinator, open `/coordinator/standards`.
2. Create a fictional category/service and a unit standard (e.g. food parcel) with structured components, quantities and units. Save/publish using the page's controls.
3. Attempt to publish a standard with no components; expect a validation error. Attempt invalid/negative component quantity if the UI allows it; expect an error and no publish.
4. Add a second distinct standard for the second request need (e.g. hygiene kit); publish it too.
5. Create a new draft version for one standard, change a component and publish. Confirm the earlier published version remains in history and is not silently rewritten.
6. Record exact service/standard names and versions for later capacity and request steps.

## 6. Charity services, capacity and reminders

1. As Charity A, open `/charity/services`; select the active organization and the published service/standard pairs created above.
2. Save supported services. Enter capacity `0` for one service and a positive amount (e.g. `2`) for another. Confirm zero is shown as current zero, while a service without today's update appears stale in the daily task list.
3. Try blank, negative, malformed and unreasonably large quantities; expect the update to be blocked with a useful message and no incorrect saved value.
4. Update each stale service for the current Cairo date. Refresh tasks; updated services should clear from the stale task list and show today's date.
5. As Charity B, select the same published standards and set a positive capacity for the service that will be split later.
6. As Coordinator, verify pending/rejected Charity B cannot appear as an eligible match. After approval of Charity A, verify its selected services and current capacity are eligible.
7. Reminder schedule: leave at least one selected service stale across the 08:00 Africa/Cairo run in an isolated rehearsal, then inspect Mailpit and available reminder status. Verify one message/intent per charity even when multiple services are stale. To avoid waiting until 08:00, do not invoke internal runner code or alter shared services during a manual browser rehearsal; mark forced-run behavior as API/test-only evidence. SMTP acceptance means Mailpit accepted the message, not an external mailbox delivery.
8. Force an SMTP failure only in a disposable isolated stack by temporarily making its test SMTP dependency unavailable, then restore it and observe retry/status. Record that you intentionally interrupted only your isolated rehearsal service. Do not claim a web-visible delivery-attempt history unless you actually find and exercise such a UI; the source currently shows capacity tasks but no reminder history page.

## 7. Beneficiary multi-need request and coordinator review

1. As Beneficiary A, open `/requests/new`. Check current catalog choices and recorded component contents.
2. Try to submit with no need, duplicate standard, invalid/zero/negative quantity, and missing authority/sharing confirmations; each should be blocked with an understandable error.
3. Submit one fictional request with two distinct needs (one positive amount each) and both confirmations. Wait for server confirmation; record the `REQ` reference/status. Do not infer assistance was delivered from submission.
4. As Beneficiary A, open `/requests/progress`; confirm only own request appears, with needs and current status.
5. As Beneficiary B (if created), verify A's request is not listed and direct access is concealed.
6. As Coordinator, open `/coordinator/requests`; inspect the request, selected standard versions/components and history.
7. Accept one need. Reject the other without a reason; expect validation. Add a fictional rejection reason and verify rejection/history.
8. For the main happy path, use a separate fresh request. Request clarification without a reason and expect validation. Then supply a fictional clarification reason.
9. **Check the current React UI for a beneficiary response action.** Source review found the API clarification-response route but no beneficiary response control in the React request/progress pages. If the UI still has no response action, record this step as **BLOCKED / web feature absent**, capture the request reference and page, and continue with a fresh request for the main acceptance/referral journey. Do not silently substitute a direct API call for a web-app acceptance step. The API route can be checked separately only if you label it API-only evidence.
10. If a response action is available in the running build, respond as Beneficiary A; confirm standard version and quantity remain unchanged. As Coordinator, accept it and confirm per-need history.
11. If a published standard changes after submission, verify the old request still shows its recorded version and no incompatible newer version is offered as a match.

## 8. Matching, partial allocation and split referral

1. Ensure both charities are approved, active, mapped to the exact standard versions on the accepted need, and have fresh positive capacity for today's Cairo date.
2. As Coordinator, open `/coordinator/matching`; choose the accepted need and inspect eligible matches.
3. Verify a pending/rejected charity, wrong standard version, stale capacity and current zero capacity are not eligible. Record each negative result; do not mutate database state directly to simulate it.
4. Allocate a portion to Charity A and the remainder to Charity B (for example request quantity 2, allocate 1 + 1). Confirm separate referral references and that assigned totals equal requested quantity, not greater.
5. Attempt an over-allocation or stale submission if the UI exposes it; expect conflict/validation and no partial write. Refresh and verify quantities did not change on failure.
6. Verify capacity reflects assignments and does not count the same portion twice. Any concurrent race is not safely reproducible by casual manual clicking; rely on the isolated PostgreSQL concurrency test for that specific property and label it automated evidence.

## 9. Charity outcome and private evidence

1. As Charity A, open `/charity/referrals`; confirm only its assigned referral(s) appear. As Charity B, confirm it sees only its own assignment.
2. Attempt to save an empty report, zero/negative quantity, quantity above assigned remainder, and empty description. Expect clear validation and no report submission.
3. Save a report draft for the assigned delivered portion with a fictional description of reported delivery and receipt.
4. Try submitting before evidence is attached; expect the API/UI to require evidence.
5. Upload a small valid fictional PDF or image, then submit the report. Record `OUT` reference/status.
6. Upload a renamed text file with PDF MIME type, an unsupported file type, and an oversized file only if safe local fixtures exist. Expect rejection. Confirm no rejected attachment is presented as uploaded.
7. As an unassigned representative/beneficiary, attempt the evidence content URL; expect denial or concealed not-found. Confirm evidence is not accessible through a public object URL.
8. In coordinator follow-up, open the evidence link and verify it is served through the authorized application route.

## 10. Coordinator follow-up, outcome review and closure

1. As Coordinator, open `/coordinator/follow-up`; inspect per-need requested, assigned, accepted and remaining quantities; referral assignments, outcome details, evidence and history.
2. Attempt to close before outcomes are accepted; expect the button disabled or API conflict. Record which behavior you observe.
3. Submit a review with missing clarification/unresolved reason; expect validation. For one report, request clarification with a fictional reason.
4. As the assigned charity, reopen its report, read the clarification note, edit the draft and resubmit with evidence. Confirm the earlier decision remains in history.
5. As Coordinator, accept the outcome. Confirm accepted quantity increments once and the report is no longer available for duplicate acceptance.
6. Exercise a partial report on a referral: report less than assigned quantity and accept it. Verify the undelivered quantity remains unresolved and the request cannot close. Release/reassignment after a partial outcome is outside Phase 1; do not expect that workflow in the demo.
7. Complete accepted reports for every required need, including both split legs. Confirm all need balances are fulfilled and accepted.
8. Close the request explicitly. Confirm completed status, coordinator actor/time history and no duplicate closure event after refresh. Beneficiary progress should reflect completed status and the accepted quantities.
9. Confirm the UI describes an outcome as the charity's report and coordinator review, not independently verified delivery.

## 11. Main error-handling matrix

| Area | Trigger | Expected result |
|---|---|---|
| Signup | Empty/malformed fields, weak password, duplicate email | Field-level or actionable form error; no false success or partial record |
| Login/session | Wrong password, expired session, anonymous protected page | Safe login/session message; no protected data or unauthenticated write |
| Roles/ownership | Wrong role, unrelated beneficiary, unassigned charity | Denied or concealed response; no private record/evidence leakage |
| Application | Missing approval support, rejection without reason, stale decision | Explainable validation/conflict; application remains unchanged |
| Catalog | Missing component, invalid quantity, stale version edit | Validation/conflict; no unintended publication or history rewrite |
| Capacity | Blank/negative value, stale Cairo date, current zero, insufficient units | Clear validation or allocation block; zero differs from stale; no over-allocation |
| Request | Missing confirmation, duplicate standard, stale catalog, missing clarification response | Error shown; no duplicate/partial request; request versions/quantity preserved |
| Matching | Unapproved/inactive charity, incompatible standard, stale capacity, insufficient balance | Candidate absent or safe conflict; no partial referral on failed split |
| Evidence | Missing file, bad MIME/signature, unsupported type, oversize, unauthorized read | Upload blocked; no public exposure; unauthorized response concealed safely |
| Outcome/closure | Missing report fields/evidence, report exceeds assignment, premature closure | Validation/conflict; accepted totals and history remain consistent |
| Dependencies | API, PostgreSQL, storage or SMTP unavailable | Clear unavailable/failure state; do not report success; check current record before retrying uncertain create |

For outage checks, use a separate disposable Compose project with unique ports/volumes. Stop only the specific service in that project, observe the app/API response, then restore it. Never stop or damage a shared or production dependency. Avoid destructive cleanup (`down -v`) unless you have confirmed the target is the disposable test project and its data can be discarded.

## 12. Reminder email observation

The web charity dashboard presents stale-capacity tasks. The reminder itself is generated by the API's scheduled background service and captured by Mailpit; it is not an email-sending button in the web UI. Keep a service stale before 08:00 Cairo and check Mailpit after the scheduled run. Record catcher timestamp, recipient, subject/body summary, and the corresponding state if the API route is inspected. If the schedule cannot be observed during your session, record it as not run rather than claiming success. Do not send real email.

## 13. Flutter Phase 1 beneficiary slice (separate)

On Android and iOS independently, using isolated API data: launch, register a fictional beneficiary, sign in separately, show an empty own-request list, submit one single-need request with both confirmations, show server-returned reference/status, and verify the request appears in that account's list. Check invalid form, expired session, denied access and unavailable API states with safe test mechanisms. Flutter Phase 1 does not include the coordinator or charity workflows or multi-need intake.

## 14. Finish and report

- [ ] Summarize results by route/role with PASS, FAIL, BLOCKED or NOT RUN; attach only redacted evidence.
- [ ] For each failure, record steps, role, generated reference if any, expected vs actual, browser console/network error summary without tokens/cookies, and whether retry changed state.
- [ ] Recheck request, need, referral, accepted quantity and capacity totals after any failed operation.
- [ ] Record the exact services and actors used and whether this was a clean isolated database or a reused local volume.
- [ ] Keep unimplemented, inaccessible or unverified requirements open; do not infer success from a page rendering, backend test, old rehearsal note or green build.
