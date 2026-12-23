# Helping Hands — Testing

## 1. Unit testing

**What we tested** — Small calculations and rules for quantities.

**How** — In `SplitReferralAllocationTests.cs`, the test starts with a required quantity of 100 and allocations of 40 and 35. It adds the allocations and checks that the total is 75 and the remaining quantity is 25. It also checks that adding 30 would exceed the requirement. This particular test checks arithmetic directly.

## 2. API integration testing

**What we tested** — Request intake and workflow behavior.

**How** — In `WorkflowValidationTests.IntakeRules.cs`, tests send a request with missing confirmations or a blank description. They check that the API responds with HTTP 400. Another case sends a description longer than the limit and checks the same rejection.

Database-backed workflow tests also exercise storing and updating requests and allocations. These checks use test data and a test database.

## 3. React component testing

**What we tested** — Registration forms and password confirmation.

**How** — In `web/tests/session/signup-password.test.cjs`, tests render each signup page, inspect the required confirmation field, enter different passwords and submit. They check that the mismatch message appears and the registration call is not made. They then enter matching values and check that the call is made.

## 4. Flutter widget testing

**What we tested** — The mobile multi-need request screen.

**How** — In `mobile/test/features/requests/multi_need_page_test.dart`, the test opens the screen with a demo repository, selects two fictional services, enters a quantity and description, checks the confirmations and submits. It checks the submitted values and the receipt shown on screen.

## 5. Manual browser and navigation testing

**What we tested** — Pages, forms and navigation.

**How** — The December web test record describes opening the landing and signup pages, submitting an empty form and opening coordinator pages. The tester compared visible results with expected results and recorded pass conditions and limitations. Some checks only covered empty states or read-only views.

## 6. Workflow rehearsal

**What we tested** — A connected request from submission to closure.

**How** — The November backend rehearsal used fictional charities and a beneficiary. The team published services, submitted two needs, accepted them, split referrals, submitted outcomes and reviewed them. It checked stored quantities and closure in PostgreSQL. This rehearsal used an API client.

## 7. Regression testing and CI

**What we tested** — Existing behavior after changes.

**How** — Automated suites rerun checks such as valid and invalid signup paths when code changes. GitHub Actions workflows build and test the web, API and Flutter projects. CI is the automation process that runs checks.

## Evidence

- `tests/HelpingHands.Api.Tests/SplitReferralAllocationTests.cs`
- `tests/HelpingHands.Api.Tests/WorkflowValidationTests.IntakeRules.cs`
- `web/tests/session/signup-password.test.cjs`
- `mobile/test/features/requests/multi_need_page_test.dart`
- `docs/phase1-web-test-record-2026-12-01.md`
- `docs/p1-58-backend-rehearsal.md`
- `.github/workflows/`

The test files describe automated checks. The dated reports identify actual observations and their limits. No new tests were run to prepare this document.
