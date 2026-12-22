# Sprint 2 summary — Bola Ghaly

## Goal and scope

The Phase 2 goal was to extend the shared system, maintain reliable verification and prepare a live discussion deployment. Bola coordinated the backlog and review gates while implementing backend and release work.

This summary follows the team's Phase 2 grouping. The [shared sprint summary](sprint-2-summary.md) records the team goal. Confirm exact meeting dates and decisions with participants.

## Work completed

### Phase 2 planning and design gate

Updated requirements and the delivery plan to include third-party requesting, client changes and deployment acceptance. Recorded the web design review as a prerequisite for implementation and separated release readiness from feature completion.

**Evidence** — [Phase 2 requirements](https://github.com/Bola-j/Helping-Hands/commit/c9941ba), [delivery plan](../../phase2-delivery-plan.md), [design proposal](../../phase2-web-design-proposal.md).

### Third-party requester API

Added requester registration and a separate intake path for another person's needs. The API checks the requester role and ownership, requires authority and sharing confirmations, and returns a server receipt. The workflow supports prior-help evidence, coordinator review, cleared evidence and requester feedback.

Idempotent intake retries reuse the same key and payload. Conflicts, unrelated records and unauthorized access are handled by the API. A report or review does not independently prove delivery.

**Evidence** — [Registration](https://github.com/Bola-j/Helping-Hands/commit/2bab3b8), [requester workflow](https://github.com/Bola-j/Helping-Hands/commit/2c8f86e), [contract and permissions](../../third-party-requester-api-status.md), [rehearsal](../../third-party-requester-rehearsal.md).

### Account validation and mail configuration

Aligned signup and login validation with the API policy and clarified password requirements in the client. Added a local Gmail SMTP configuration option for the agreed environment. Mail configuration requires protected credentials and a verified sender for live delivery.

**Evidence** — [Email validation](https://github.com/Bola-j/Helping-Hands/commit/2d98313), [password guidance #255](https://github.com/Bola-j/Helping-Hands/issues/255) ([PR #256](https://github.com/Bola-j/Helping-Hands/pull/256)), [SMTP override PR #251](https://github.com/Bola-j/Helping-Hands/pull/251), [deployment guide](../../azure-deployment-plan.md).

### Coordinator assignment charity contacts

Added assigned charity display name and active representative contact emails to coordinator follow-up progress responses and UI assignment cards, with English/Arabic labels, an empty state when unavailable, and focused PostgreSQL API and frontend rendering tests.

**Evidence** — [PR #268](https://github.com/Bola-j/Helping-Hands/pull/268), [Issue #267](https://github.com/Bola-j/Helping-Hands/issues/267), [Issue #269](https://github.com/Bola-j/Helping-Hands/issues/269), [Issue #270](https://github.com/Bola-j/Helping-Hands/issues/270).

### Deployment and recovery

Prepared Azure hosting, private database and storage networking, release images and deployment automation. The release workflow checks the revision, creates a paired encrypted backup and deploys through restricted access. The guide documents recovery and secret handling.

**Evidence** — [Azure setup](https://github.com/Bola-j/Helping-Hands/commit/963591b), [release automation](https://github.com/Bola-j/Helping-Hands/pull/238), [deployment and recovery guide](../../azure-deployment-plan.md).

## Verification and acceptance

The [Phase 2 delivery plan](../../phase2-delivery-plan.md) lists the release gates. The [deployment guide](../../azure-deployment-plan.md) records public HTTPS reachability and remaining checks, including live security, mail delivery, paired restore and role host configuration.

Check the exact deployed revision and its workflow results before accepting a release. A reachable page alone does not establish the complete role journeys.

## Challenges and resolutions

- **Requester privacy** — Restrict progress and cleared evidence to authorized submissions. Cover wrong-role and unrelated-record cases in API tests.
- **Release safety** — Block deployment on failed checks or backup creation. Keep private keys and credentials outside source control.
- **Environment constraints** — Track DNS, mail sender approval, budget and backup restoration as explicit release decisions.

## Review and retrospective

Suggested demonstration

1. Show a fictional requester submission and its authorized progress.
2. Review role restrictions and failure cases using the linked API evidence.
3. Show the release revision, workflow results, backup procedure and outstanding live checks.
4. Record team feedback, agreed actions and owners in the meeting notes.

Actual retrospective decisions and final live acceptance require the team's recorded review.

## Account welcome messages

The API sends role-specific welcome messages after successful account creation. The sending path handles SMTP failure without undoing the account. Invalid or duplicate registrations do not trigger a welcome message. Local Gmail configuration supports a controlled demo with protected credentials.

**Evidence** — [Welcome email #229](https://github.com/Bola-j/Helping-Hands/issues/229), [PR #231](https://github.com/Bola-j/Helping-Hands/pull/231), [SMTP configuration PR #251](https://github.com/Bola-j/Helping-Hands/pull/251).

## Azure infrastructure and deployment

The hosting plan establishes a budget, protected access and a private network for PostgreSQL and evidence storage. Azure infrastructure and Docker Compose provide the environment for the API and web client.

The release workflow promotes a known revision after required checks. It creates an encrypted paired backup before migration, checks readiness and records the release result. The deployment guide describes recovery, secret handling and teardown.

**Acceptance evidence** — [Hosting plan #49](https://github.com/Bola-j/Helping-Hands/issues/49), [infrastructure #227](https://github.com/Bola-j/Helping-Hands/issues/227), [deployment #51](https://github.com/Bola-j/Helping-Hands/issues/51), [automated backups #239](https://github.com/Bola-j/Helping-Hands/issues/239) ([PR #240](https://github.com/Bola-j/Helping-Hands/pull/240), [PR #241](https://github.com/Bola-j/Helping-Hands/pull/241)), [release automation PR #238](https://github.com/Bola-j/Helping-Hands/pull/238), [rollback verification PR #262](https://github.com/Bola-j/Helping-Hands/pull/262), [Azure guide](../../azure-deployment-plan.md).

## Three-host release review

The redesigned release review covers admin, charity and requester hosts, with Ali coordinating the web journeys and Bola coordinating the API and release checks. The review records the exact revision, hosts, browser versions, viewports and workflow runs.

The acceptance walkthrough covers registration and sign-in, charity capacity and outcomes, coordinator review, requester intake and progress, cleared evidence and dispute handling. Security checks cover wrong-role access, unrelated records, session expiry and antiforgery. Arabic layout, keyboard use and responsive behavior are included.

**Acceptance evidence** — [Three-host release #228](https://github.com/Bola-j/Helping-Hands/issues/228), [delivery gates](../../phase2-delivery-plan.md), [deployment guide](../../azure-deployment-plan.md).

## Evidence boundary

The deployment guide records the single-host HTTPS result and its revision. Issue `#228` was closed with repository owner approval based on linked single-host Azure verification, API migration/rollback rehearsal, and web CI evidence (`#261`, `#262`, `#264`); three separate HTTPS hosts and the complete deployed browser/security matrix are not established by those links. Mail relay acceptance and inbox delivery are recorded separately. Review the linked run and restore evidence before presenting those checks as passed.
