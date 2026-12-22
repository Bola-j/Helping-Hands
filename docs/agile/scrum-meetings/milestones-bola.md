# Bola Ghaly — Backend and Scrum milestones

## Purpose and responsibilities

Bola Ghaly (`@Bola-j`) serves as Scrum Master and backend developer. The work covers requirements, API behavior, access control, integration checks and deployment coordination. The team maintains the database, web and mobile contributions under their respective owners.

Helping Hands records and coordinates requests for assistance. Charities arrange assistance outside the platform. A participant's report and a coordinator's review do not independently establish delivery.

## 1. Requirements and delivery planning

**Goal** — Give the team a shared description of the problem, roles, workflows and acceptance criteria.

**Deliverables**

- Business, product and software requirements describing who uses the system and what each role may do.
- API and database plans, dependency ordering, sprint backlogs and review criteria.
- A contribution workflow that links individual work to issues, branches, reviews and checks.

**Review criteria** — Trace a beneficiary request from registration to review and closure. Explain where the web and mobile clients use the same API and where role permissions differ.

**Evidence** — [Business requirements](../../BRD.md), [product requirements](../../PRD.md), [SRS](../../SRS.md), [API plan](../../api-v1-plan.md), [Phase 1 roadmap](../../api-demo-scrum-roadmap.md) and [contribution workflow](../../phase1-contribution-workflow.md).

## 2. Phase 1 — API and secure foundation

**Goal** — Provide a working shared API for fictional account and request workflows.

**Deliverables**

- ASP.NET Core API with PostgreSQL persistence, authentication cookies, antiforgery protection and role checks.
- Registration and sign-in, charity application review, service standards and request processing.
- Local Docker services for the API, database, private evidence storage and mail capture.
- Automated API verification and a reproducible backend rehearsal.

**Dependencies** — Reviewed database migrations, isolated local services, client session integration and appropriate role fixtures.

**Review criteria** — Show successful registration and separate sign-in, reject unrelated record access, and follow a request through authorized review, allocation and closure.

**Evidence** — [API foundation](https://github.com/Bola-j/Helping-Hands/commit/a9328bf), [registration](https://github.com/Bola-j/Helping-Hands/commit/4c25df0), [authorization](https://github.com/Bola-j/Helping-Hands/commit/e180f4e), [catalog and requests](https://github.com/Bola-j/Helping-Hands/commit/53e5db2), [backend rehearsal](../../p1-58-backend-rehearsal.md).

## 3. Phase 1 — Workflow integrity and verification

**Goal** — Keep request, referral, capacity and evidence changes consistent through the full workflow.

**Deliverables**

- Version-aware catalog and request operations, role-scoped progress and explicit closure.
- Capacity locking, stale-version checks and rollback coverage against isolated PostgreSQL.
- Evidence access checks, storage recovery and local reminder verification.
- Rehearsal records that distinguish API checks from browser and mobile demonstrations.

**Review criteria** — Exercise rejected stale or insufficient-capacity operations, confirm private evidence is protected and show the recorded request state after a successful closure.

**Evidence** — [Role-scoped progress](https://github.com/Bola-j/Helping-Hands/commit/c761eed), [explicit closure](https://github.com/Bola-j/Helping-Hands/commit/4b1ac71), [allocation locking guide](../../postgres-allocation-locking.md), [recovery verification](../../local-service-recovery-verification.md), [Phase 1 rehearsal](../../p1-58-backend-rehearsal.md).

## 4. Phase 2 — Requester API and release preparation

**Goal** — Extend the shared API for third-party requesting and prepare a repeatable deployment process.

**Deliverables**

- Separate requester registration, intake, owned request progress, prior-help evidence and feedback contracts.
- Coordinator review and clearance rules for eligible records and evidence.
- Updated requirements and release planning, including web design approval and client dependencies.
- Azure deployment configuration, protected environment setup, release checks and paired encrypted backups.

**Review criteria** — Verify requester ownership and denial cases, inspect the release revision and backup evidence, and record outstanding live environment checks.

**Evidence** — [Requester backend](https://github.com/Bola-j/Helping-Hands/commit/2c8f86e), [requester contract](../../third-party-requester-api-status.md), [Phase 2 plan](../../phase2-delivery-plan.md), [release automation](https://github.com/Bola-j/Helping-Hands/pull/238), [deployment guide](../../azure-deployment-plan.md).

## Review record

These milestones summarize repository work and linked evidence. Review dates, attendance, acceptance and retrospective actions should be confirmed from the team's meeting records. Live deployment acceptance depends on the release guide's current verification status.

## 5. Hosting and release acceptance

### Hosting and private infrastructure — #49, #227

**Goal** — Run the fictional-data demo on an Azure Linux VM with protected services.

The hosting plan covers student credits, regional costs, budget alerts and teardown. Docker Compose runs the API, web client, PostgreSQL and private object storage. HTTPS ingress is public. Database and storage ports remain private, and administrative access is restricted.

**Acceptance evidence** — Review the infrastructure definition, provisioned resources, public HTTPS, private networking, persistent volumes, protected configuration and paired database/evidence restore. Record actual cost and operator decisions.

**Sources** — [Hosting plan #49](https://github.com/Bola-j/Helping-Hands/issues/49), [Infrastructure #227](https://github.com/Bola-j/Helping-Hands/issues/227), [Azure deployment guide](../../azure-deployment-plan.md).

### Automated deployment — #51

**Goal** — Promote a reviewed revision through a repeatable release process.

The release process checks the selected revision, builds matching images, creates a paired encrypted backup, runs migrations and checks service readiness. Deployment access and runtime credentials are protected. Recovery depends on database compatibility and the paired backup.

**Acceptance evidence** — Link the release run, commit, migration, backup and readiness results. Record the migration and restore rehearsal, rollback decision and authorized operator. Check fictional sign-in, protected reads and writes, denial and private evidence behavior.

**Sources** — [Deployment #51](https://github.com/Bola-j/Helping-Hands/issues/51), [release automation PR #238](https://github.com/Bola-j/Helping-Hands/pull/238), [deployment and recovery guide](../../azure-deployment-plan.md).

### Three-host release verification — #228

**Goal** — Verify the redesigned web journeys at the agreed admin, charity and requester HTTPS hosts.

**Acceptance evidence**

- Record the deployed commit, artifacts, workflow runs, hostnames, browser versions and viewports.
- Exercise registration, sign-in, charity capacity and outcomes, coordinator review, and requester intake and progress.
- Check direct links, wrong-host guidance, role restrictions, unrelated records, antiforgery, session expiry and private evidence.
- Review responsive layouts, keyboard and touch interaction, Arabic direction and failure states.
- Record the rollback rehearsal and team acceptance decision.

The three-host acceptance criteria require DNS, cookie scope and TLS checks across separate admin, charity and requester hosts. Issue `#228` was closed with repository owner approval based on linked single-host Azure verification, API migration/rollback rehearsal, and web CI evidence (`#261`, `#262`, `#264`); the three separate HTTPS hosts and full deployed browser/security matrix are not established by those links.

**Sources** — [Release verification #228](https://github.com/Bola-j/Helping-Hands/issues/228), [Phase 2 delivery plan](../../phase2-delivery-plan.md), [deployment guide](../../azure-deployment-plan.md).

### Coordinator assignment charity contacts — #267, #269, #270

Added assigned charity display name and active representative contact emails to coordinator follow-up responses and assignment cards, with English/Arabic labels, an empty state when unavailable, and focused PostgreSQL API and frontend rendering tests.

**Sources** — [PR #268](https://github.com/Bola-j/Helping-Hands/pull/268), [Issue #267](https://github.com/Bola-j/Helping-Hands/issues/267), [Issue #269](https://github.com/Bola-j/Helping-Hands/issues/269), [Issue #270](https://github.com/Bola-j/Helping-Hands/issues/270).

### Account messages and signup validation — #229, #251, #255

Welcome messages use the existing SMTP integration after successful registration. Role-specific messages cover beneficiary, charity representative and third-party requester accounts. Failed mail delivery must not undo an account. Local SMTP configuration and protected sender credentials support a controlled demonstration. Signup now displays complete password requirements (`#255`/PR `#256`).

**Sources** — [Welcome email #229](https://github.com/Bola-j/Helping-Hands/issues/229), [PR #231](https://github.com/Bola-j/Helping-Hands/pull/231), [Gmail override PR #251](https://github.com/Bola-j/Helping-Hands/pull/251), [password requirements #255](https://github.com/Bola-j/Helping-Hands/issues/255), [PR #256](https://github.com/Bola-j/Helping-Hands/pull/256).

## Issue coverage

| Work area | Linked issues | Scope |
|---|---|---|
| Requirements and coordination | [#1](https://github.com/Bola-j/Helping-Hands/issues/1), [#2](https://github.com/Bola-j/Helping-Hands/issues/2), [#3](https://github.com/Bola-j/Helping-Hands/issues/3), [#4](https://github.com/Bola-j/Helping-Hands/issues/4) | Assess gaps, align requirements, maintain the board and track contributions. |
| Shared foundations | [#5](https://github.com/Bola-j/Helping-Hands/issues/5), [#6](https://github.com/Bola-j/Helping-Hands/issues/6), [#7](https://github.com/Bola-j/Helping-Hands/issues/7), [#53](https://github.com/Bola-j/Helping-Hands/issues/53), [#52](https://github.com/Bola-j/Helping-Hands/issues/52), [#148](https://github.com/Bola-j/Helping-Hands/issues/148) | Coordinate database, local services and web dependencies with their contributors. |
| Identity and access | [#8](https://github.com/Bola-j/Helping-Hands/issues/8), [#9](https://github.com/Bola-j/Helping-Hands/issues/9), [#10](https://github.com/Bola-j/Helping-Hands/issues/10), [#193](https://github.com/Bola-j/Helping-Hands/issues/193) | Secure sessions, registration, login, role checks and email validation. |
| Catalog and requests | [#12](https://github.com/Bola-j/Helping-Hands/issues/12), [#13](https://github.com/Bola-j/Helping-Hands/issues/13), [#14](https://github.com/Bola-j/Helping-Hands/issues/14), [#54](https://github.com/Bola-j/Helping-Hands/issues/54), [#27](https://github.com/Bola-j/Helping-Hands/issues/27), [#28](https://github.com/Bola-j/Helping-Hands/issues/28), [#113](https://github.com/Bola-j/Helping-Hands/issues/113) | Version standards, record individual needs and support request submission. Schema work is coordinated with the database contributor. |
| Review and outcomes | [#16](https://github.com/Bola-j/Helping-Hands/issues/16), [#30](https://github.com/Bola-j/Helping-Hands/issues/30), [#37](https://github.com/Bola-j/Helping-Hands/issues/37), [#39](https://github.com/Bola-j/Helping-Hands/issues/39), [#40](https://github.com/Bola-j/Helping-Hands/issues/40), [#42](https://github.com/Bola-j/Helping-Hands/issues/42), [#57](https://github.com/Bola-j/Helping-Hands/issues/57) | Review charities and needs, expose authorized progress, handle private evidence and record explicit closure. |
| Verification | [#44](https://github.com/Bola-j/Helping-Hands/issues/44), [#46](https://github.com/Bola-j/Helping-Hands/issues/46), [#47](https://github.com/Bola-j/Helping-Hands/issues/47), [#48](https://github.com/Bola-j/Helping-Hands/issues/48), [#59](https://github.com/Bola-j/Helping-Hands/issues/59), [#132](https://github.com/Bola-j/Helping-Hands/issues/132), [#201](https://github.com/Bola-j/Helping-Hands/issues/201), [#205](https://github.com/Bola-j/Helping-Hands/issues/205), [#50](https://github.com/Bola-j/Helping-Hands/issues/50) | Run regression, migration and recovery checks, fix Playwright CI stability (PR `#202`), rehearse workflows and record evaluation evidence. |
| Phase 2 | [#49](https://github.com/Bola-j/Helping-Hands/issues/49), [#217](https://github.com/Bola-j/Helping-Hands/issues/217), [#229](https://github.com/Bola-j/Helping-Hands/issues/229), [#239](https://github.com/Bola-j/Helping-Hands/issues/239), [#255](https://github.com/Bola-j/Helping-Hands/issues/255), [#267](https://github.com/Bola-j/Helping-Hands/issues/267), [#269](https://github.com/Bola-j/Helping-Hands/issues/269), [#270](https://github.com/Bola-j/Helping-Hands/issues/270), [#227](https://github.com/Bola-j/Helping-Hands/issues/227), [#51](https://github.com/Bola-j/Helping-Hands/issues/51), [#228](https://github.com/Bola-j/Helping-Hands/issues/228) | Requester contracts, welcome messages, signup guidance, coordinator charity contacts (PR `#268`), automated backups (PR `#240`, `#241`), rollback checks (PR `#262`), Azure infrastructure, deployment and release verification. |

The issue links include direct implementation responsibilities and shared coordination dependencies. The linked evidence identifies the contribution and verification scope.
