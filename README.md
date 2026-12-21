# Helping Hands

[Live application](https://hh-live.belgiumcentral.cloudapp.azure.com) · [Phase 2 delivery plan](docs/phase2-delivery-plan.md)

Helping Hands is a proposed platform that helps people request assistance and lets platform coordinators refer requests to approved charities or individual donors and contributors. It records who handles each referral, its progress, and evidence of reported delivery and receipt.

The platform does not collect or hold money or goods, operate a warehouse, manage inventory or charity accounting, or take a share of contributions. The charity or contributor delivers assistance outside the platform.

## How it works

1. A beneficiary registers through `POST /api/v1/auth/register/beneficiary`, which creates a linked profile. A charity representative registers through `POST /api/v1/auth/register/charity`, which creates a pending application; an authorized coordinator approves, rejects, or leaves it pending. Approval activates the charity. Registration does not sign the new account in; login is a separate request.
2. For Phase 1, a beneficiary submits their own request. Third-party and coordinator-on-behalf intake remain later scope. Requests can be for goods, money, or an organizational referral subtype such as tutoring or transport.
3. A coordinator reviews the request and may split mixed needs into linked requests. Any request type can be referred to an approved charity or individual contributor, and a request can be divided among several recipients.
4. Each recipient handles its assigned portion and supplies evidence that the assistance was delivered and received, including for money. The platform tracks the reported outcome and any unresolved need.

Individual contributors register and need coordinator approval before referral. Recipients provide an outcome description and attachment(s) addressing delivery and receipt; a coordinator reviews them before marking a referral complete. Access is limited by role and involvement. Evidence and review are not a guarantee of independently verified delivery.

## First version

The full first-version scope covers charity and contributor approvals, request submission and review, splitting and referrals, evidence, progress tracking, and role-appropriate access using fictional people and sample data. The Phase 1 target includes beneficiary self-intake, mixed needs, split referrals, charity capacity, reminders, evidence review and explicit closure. Contributor approval, third-party intake and release/reassignment remain later scope. Real donations, payment processing, subscription billing, detailed service delivery management, and live operations are outside the demonstration.

The potential service model may be supported by subscriptions, grants, or sponsorships; adoption and funding require validation. A real launch also requires partner input and appropriate local review.

## Project team

- **Bola Ghaly** — backend development.
- **Ziad Walid** — database and architecture design.
- **ali fathy** — React JavaScript web application UI and browser workflows.
- **Hussien Okely** — Cross-Platform Mobile App Dev (Flutter).

These are areas of responsibility; the team collaborates on planning, integration, reviews, and testing. Bola Ghaly serves as Scrum Master.

## Project documents

- [Business Requirements Document](docs/BRD.md)
- [Product Requirements Document](docs/PRD.md)
- [Software Requirements Specification](docs/SRS.md)
- [System models](docs/models.md), [Phase 1 database design proposal](docs/database-design.md), and [architecture and compatibility](docs/architecture.md)
- [API v1 plan](docs/api-v1-plan.md), [API demo Scrum roadmap](docs/api-demo-scrum-roadmap.md), [API demo walkthrough](docs/api-demo-walkthrough.md), and [full-app Scrum roadmap](docs/scrum-roadmap.md)
- [Backend delivery breakdown](docs/phase1-backend-delivery-breakdown.md) and [first foundation milestone](docs/phase1-foundation-milestone.md).
- [Local service restart and recovery verification](docs/local-service-recovery-verification.md) records the isolated P1-56 exercise and its limits.
- [Full idea and business model — original reference](docs/references/helping-hands-full-idea.md). The current BRD supersedes its inventory, financial management, and direct service-coordination model.

## API demo (work in progress)

The .NET 10 API and React website support the Phase 1 fictional-data workflows documented in the [API demo roadmap](docs/api-demo-scrum-roadmap.md). The beneficiary-only Flutter app covers account access, single-need request submission and the beneficiary's own list; mobile multi-need intake, progress details, and third-party requester and charity workflows remain outside Phase 1. The owner reports full manual and automated validation of the app, including the previously listed Phase 1 browser/API, Flutter, recovery and deployment acceptance scenarios. See the [Phase 1 evidence record](docs/phase1-web-test-record-2026-12-01.md) and [implementation checklist](docs/phase1-implementation-checklist.md) for the dated evidence and completion note. Use fictional records only; do not use this build for real operations.

For local development, install the .NET 10 SDK, a compatible `dotnet-ef` tool and Docker with its engine running. Copy `.env.example` to `.env` and choose local credentials. PostgreSQL and the S3-compatible SeaweedFS service bind to loopback ports 55432 and 9000; make sure they are available. Set matching S3 access and secret keys using ASCII letters and digits only. Add `DEV_CERT_PASSWORD` in `.env`. Demo account seeding uses separate credentials as described below; passwords must satisfy ASP.NET Identity password policy.

Create a local HTTPS certificate using the same password as `DEV_CERT_PASSWORD`. Do not commit this file or password:

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
# Edit .env and set the local service and fictional account credentials.
./scripts/run-local-demo.ps1
```

`run-local-demo.ps1` is the one-command startup path for PowerShell 5.1. It validates/re-exports the certificate, starts PostgreSQL/Mailpit/private storage, waits for bucket setup, applies migrations, seeds the coordinator, builds/starts API and web, and waits for health/readiness. It stops at the first error and preserves existing Docker volumes. On completion, it prints the fictional coordinator email and generated password; the password is also stored in ignored `.local/demo-coordinator-credentials.txt`.

The demo opens the Mailpit inbox at `http://localhost:8025` without a separate browser login. Mailpit remains bound to localhost, and SMTP still requires the configured credentials. Other Compose startup commands retain Mailpit's normal UI authentication.

### Send real email through Gmail

Local development uses Mailpit by default. To send real messages through a Gmail account, enable 2-Step Verification on that Google account and create an App Password if Google offers that option. Google AI Pro does not provide SMTP credentials. Keep the App Password only in the ignored local `.env` file or deployment secret store.

Create `.local/gmail-smtp.env` with the SMTP settings below. The `.local` directory is ignored by Git, so this file stays on your machine. Put your full Gmail address in both address fields and the App Password in the password field. Never commit or share this file.

```dotenv
Smtp__Host=smtp.gmail.com
Smtp__Port=587
Smtp__Username=your-address@gmail.com
Smtp__Password=your-google-app-password
Smtp__FromAddress=your-address@gmail.com
Smtp__UseSsl=true
```

Then start Compose with the Gmail override:

```powershell
$env:COMPOSE_FILE = 'compose.yaml;compose.gmail.yaml'
docker compose up -d --build api
```

The override configures `smtp.gmail.com` on port `587` with TLS and uses the Gmail account as the sender. Send a test to an inbox you can check. Gmail may block SMTP access or limit sending, and relay acceptance alone does not confirm inbox delivery. Unset `COMPOSE_FILE` after the test to return to the normal Mailpit setup.

After PostgreSQL is running and migrations are applied, `scripts/seed-demo-coordinator.ps1` seeds the local Development demo coordinator. The login email is **`coordinator@example.test`**. If `DemoSeed__CoordinatorPassword` is set in `.env`, the script uses that value; otherwise it generates a password and saves it to the ignored local file `.local/demo-coordinator-credentials.txt`. Read that file locally to sign in at `https://localhost:8444/login`. The script also seeds the demo Administrator required by the existing seed routine, using configured `DemoSeed__AdminEmail` and `DemoSeed__AdminPassword` when provided or local defaults when absent. It never prints the Administrator password. Existing accounts are not promoted or have their password changed; if the configured demo email already belongs to a different role, seeding fails safely. Keep the generated credentials local and use fictional data only.

For an isolated second stack, use a distinct Compose project name and set unique loopback `WEB_HOST_PORT`, `API_HOST_PORT`, `POSTGRES_HOST_PORT`, and `S3_API_HOST_PORT` values in its separate environment file. Set `DEV_HTTPS_DIR` to that stack's certificate directory, containing `dev.pfx`, `dev.crt` and `dev.key` exported from the same certificate. Update the host-side `ConnectionStrings__HelpingHands` and `EvidenceStorage__ServiceUrl` to match those host ports, and keep the host connection username aligned with `POSTGRES_USER`; containers continue to use internal service names and ports. A project name isolates Compose-managed volumes but does not by itself prevent host-port collisions. Keep existing volumes intact.

If you have an existing `.env`, preserve it and rename `MINIO_ROOT_USER`, `MINIO_ROOT_PASSWORD`, and `MINIO_API_HOST_PORT` to `S3_ACCESS_KEY`, `S3_SECRET_KEY`, and `S3_API_HOST_PORT`; update the matching `EvidenceStorage__...` host settings. Remove the obsolete console-port setting. Do not overwrite the existing file.

SeaweedFS uses a private S3 identity generated from the local environment. Its volume format is distinct from MinIO: do not reuse an existing MinIO volume without a separately verified migration. The service is for local development and allows up to ten SeaweedFS volumes; this is a demo capacity limit, not a production sizing recommendation.

Inside the development container, the API receives the PostgreSQL password separately from the connection string through its environment. The migration command runs on the host using the loopback connection from `.env`. The API container uses Compose service names for PostgreSQL and the S3 service; it does not run migrations automatically. The explicit seed command works only in Development and does not promote an existing unrelated account. The launcher reads unquoted `KEY=VALUE` entries from `.env` into the process, restores previous values on exit, and supports values containing `=`. `.env` and `.local` are ignored by Git and excluded from the Docker build context. Never commit credentials; use a secret manager or deployment environment for real deployments.

The API runs evidence-storage reconciliation on startup and then every 60 minutes. It removes staged objects and unreferenced private objects older than 24 hours; PostgreSQL attachment metadata protects valid uploads. Use an exclusive bucket for each application database and environment, because the sweep reconciles objects against one database. For Docker Compose, set `EVIDENCE_CLEANUP_INTERVAL_MINUTES` and `EVIDENCE_ORPHAN_RETENTION_HOURS` in `.env`; direct API deployments can use the `EvidenceStorage__CleanupIntervalMinutes` and `EvidenceStorage__OrphanRetentionHours` settings. A failed database or storage pass is logged and retried on the next interval. Promoted uploads are retained until reconciliation when a metadata commit fails ambiguously, preventing a committed attachment from pointing to a deleted object.

Open `https://localhost:8444` for the web application. Its HTTPS proxy serves the exported web app and forwards `/api/v1` to the API over HTTPS, verifying the API certificate against `dev.crt` for `localhost`. `DEV_HTTPS_DIR` defaults to `.local/https`; keep `dev.key` private because its PEM key is not encrypted, and never commit any certificate or key. `WEB_HOST_PORT` changes the loopback port. The web and API certificates must be exports of the same local development certificate; regenerate both exports together if it changes.

The proxy resolves the API service through Docker DNS and refreshes the address periodically, so it can reconnect after the API container is replaced. It bounds DNS and connection attempts; an unavailable API returns a gateway error. Requests already connected to an unresponsive API can take up to 30 seconds of inactivity to time out.

Use `https://localhost:8443/health` for API liveness, `/ready` for PostgreSQL readiness, and `/openapi/v1.json` for the development OpenAPI document. Authentication uses secure cookies: an HTTP client must retain cookies, request `/api/v1/auth/antiforgery`, and send its token in the `X-CSRF-TOKEN` header on each unsafe request. If a requester creates a charity application, sign out and in again to refresh the representative role in the cookie. To run the API directly on the host instead, use `./scripts/run-api.ps1` and `https://localhost:5087`.

Build with `dotnet build HelpingHands.slnx`. For a containerized API, use `docker compose stop` to stop local services and `docker compose up -d` to restart them; stopping retains volumes. For an API running directly on the host, press Ctrl+C. If startup fails, inspect `docker compose ps -a` and `docker compose logs storage storage-init api`; confirm credentials, available ports, certificate access and image pulls before retrying. Do not delete volumes containing data you need. The current file-processing policy is intended only for fictional demo evidence and is not approved for production.

## Web application

The browser client is a React JavaScript website (not a PWA). P1-WEB-02 establishes its build, session checks and container foundation; P1-WEB-01 owns the complete route and beneficiary workflow rebuild. Both block downstream UI feature work. Install Node.js and run the website:

```powershell
cd web
npm ci
npm run dev
```

Open `http://localhost:8081`. Run `npm run build` and `npm run test:session` from `web` to check the frontend and session client. The React site has Home, How it works, `/demo`, `/login`, signup routes, `/coordinator/standards`, `/coordinator/requests`, `/coordinator/matching`, `/coordinator/follow-up`, `/charity/application`, `/charity/services`, `/charity/referrals`, `/coordinator/applications`, `/requests/new`, and `/requests/progress`. Coordinators and Administrators can review multi-need assistance requests, inspect each need's recorded service-standard version and components, decide or request clarification, and review decision history. Legacy single-need requests are shown as read-only in this workspace because they use a separate API contract. Charity representatives can see their application status/history and upload one supporting file while pending; Coordinators and Administrators can review applications, open private documents and record approval or reasoned rejection. The standards workspace manages categories, service versions, unit standards, draft versions and components; published versions remain read-only and earlier versions stay available in history.

The `/demo` page lets a beneficiary register, sign in, submit a single-need request and see their own requests. It needs the API, so use the HTTPS container setup and open `https://localhost:8444/demo` for live sessions; at `http://localhost:8081` there is no API proxy and `/demo` shows a "session service is unavailable" message. The beneficiary route was exercised manually against a local Docker stack in PR #163. Other Phase 1 web screens are tracked in their own tickets.

The `/requests/new` page is for signed-in beneficiaries. It loads the beneficiary's visible profile and current published catalog, allows up to 50 distinct standards with quantities in one request, and displays the generated request reference and status after the API accepts it.

The `/charity/services` page is for signed-in charity representatives. It lets them select published services and unit standards, view each standard's component contents, and enter direct available-now capacity. The page distinguishes a current zero balance from a stale service that needs today's update and displays the last update date.

The charity services dashboard also lists each selected service and standard that needs today's capacity update. Saving capacity reloads the task list, so the task clears when the API confirms the update; a refresh control and visible error messages cover failed loads or updates.

The session provider in `web/src/session` checks the current user on startup, obtains antiforgery tokens for writes, and sends same-origin cookies. Its queued writes cancel when the observed session changes; expired, denied and unavailable responses remain distinct. The `/demo` route mounts that provider. The web source is JavaScript; the earlier Expo/TypeScript prototype source has been removed. `npm run test:session` exercises this contract.

The live browser tests in `web/tests/browser` run only against a disposable isolated stack with `SESSION_TEST_URL` and `SESSION_TEST_ALLOW_WRITE=isolated`; the environment flag does not itself establish isolation. `test_live_demo_flow.py` registers one fictional beneficiary, signs in, submits a single-need request and signs out through `/demo`.

GitHub Actions runs `.github/workflows/web-ci.yml` on pushes and pull requests. It builds the React JavaScript website, runs session-client tests, and checks browser navigation, role links, form validation, antiforgery header/cookie forwarding, beneficiary submission, coordinator outcome review/closure, denied access and unavailable-service messages. The role/workflow browser scenarios use deterministic fictional API responses; backend authorization and antiforgery enforcement are covered by the separate API suite. These tests do not demonstrate a live browser-to-API rehearsal.

For browser tests, install the Python dependencies with `python -m pip install -r tests/requirements.txt` and run `python -m playwright install chromium`. With the web server running at `http://localhost:8081`, run `python -m unittest discover -s tests -p test_navigation.py` and `python -m unittest discover -s tests -p test_role_workflows.py` from `web`. Set `WEB_TEST_URL` if Vite uses another port. The live browser tests in `web/tests/browser` remain separate and require a disposable isolated HTTPS stack.

To test the containerized proxy, install Docker and OpenSSL and start the Docker engine. From the repository root, run `python -m unittest discover -s web/tests -p test_proxy_integration.py`. The tests build the web image and use an isolated HTTPS fixture, temporary certificates and uniquely named Docker resources; they do not test the real API or database.

## Automated tests

The unit and HTTP validation suite runs without PostgreSQL or S3: `dotnet test HelpingHands.slnx --filter "Category!=PostgresIntegration"`. It excludes real-database and evidence workflow scenarios, so it is not full application verification.

Login and signup use a fixed-window auth limit of 20 requests per minute by default. `RateLimiting__AuthPermitLimit` can override the limit for a deployment policy; CI sets a higher value only for its shared integration-test host.

The full suite requires three separate, disposable PostgreSQL databases and a private disposable S3-compatible bucket. Supply connection strings through locally configured process environment variables `P108_TEST_POSTGRES`, `P1_WORKFLOW_POSTGRES`, and `P1_E2E_POSTGRES`, with database names beginning `helping_hands_p108`, `helping_hands_workflow`, and `helping_hands_p108_e2e` respectively. Configure `P1_TEST_S3_URL` as a loopback HTTP(S) endpoint, `P1_TEST_S3_BUCKET` as an exclusive bucket beginning `helping-hands-test-`, and `P1_TEST_S3_ACCESS_KEY` and `P1_TEST_S3_SECRET_KEY` using fictional local credentials. Store credentials only in ignored local configuration; never use a shared database or bucket. The fixtures apply existing migrations and leave fictional data in these dedicated services. The workflow database user also needs permission to create and drop a uniquely named disposable database for the catalog migration upgrade and rollback test. Naming checks are safeguards, not proof that a service is isolated.

Run `dotnet test HelpingHands.slnx` with all test settings present. The API workflow creates disposable PostgreSQL databases and starts private storage only as a dependency for evidence behavior tests. It runs unit/HTTP, PostgreSQL-backed API integration, and API evidence workflow tests separately. Service startup is not reported as a software test. The pull request change gate requires API production changes to include C# application tests; reviewers must still assess behavioral coverage. API and web workflows run on push and pull request. The protected `main` branch requires pull requests and passing, up-to-date API and web checks; it does not require approvals. These protections apply to administrators.

## Repository status

The BRD is the business baseline. The PRD and SRS are finalized working requirements baselines, subject to normal change control; the database structure is confirmed; supporting models and the PostgreSQL mapping still require implementation and verification. The demo API is under development and has not yet passed complete end-to-end verification.

The Git commit dates in the initial project sequence were reconstructed at the project owner's request; they do not establish when work or validation actually occurred. Recorded stakeholder and owner validation dates in the documents retain their actual meaning.

### Local startup credential recovery

- If the API log says the PFX certificate password is incorrect, enter the exact `DEV_CERT_PASSWORD` from `.env` at the setup prompt and re-export `.local/https/dev.pfx` and `.local/https/dev.crt`. The PFX password used by the API container must match `DEV_CERT_PASSWORD`. Rebuild/restart only the API and web containers afterward: `docker compose up -d --build api web`.
- PostgreSQL reads `POSTGRES_PASSWORD` only when its data directory is first initialized. If a reused volume rejects the password in `.env`, do not delete the volume. Open a local psql session inside the existing container with `docker exec -it -u postgres helping-hands-postgres-1 psql -d postgres`, run `\password helping_hands` and enter the password you want to use, then update both `POSTGRES_PASSWORD` and the password in `ConnectionStrings__HelpingHands` in `.env` to that same value. Retry `./scripts/run-api.ps1 -Migrate`.
- If migrations fail, do not seed or treat the API as ready. After migrations succeed, run `./scripts/seed-demo-coordinator.ps1`, then start/rebuild API and web services. Check `docker compose ps -a` and `docker compose logs --tail 80 api` before opening the app.
