# Mobile requirements traceability and system models

## Scope and evidence

Issue [#159](https://github.com/Bola-j/Helping-Hands/issues/159) covers the Flutter client in Phases 1 and 2. This is an implementation map, not approval of the whole product. The source baseline is `af50617` on `main` (the local application tree matched that revision at review). Routes below are relative to the shared ASP.NET Core API, under `/api/v1`. The API owns authorization and persistence.

Status terms used below

- **Implemented** means the described code path exists. It does not imply a fresh device or live API test.
- **Blocked** means a required behavior cannot be relied on from the current source.
- **Planned** means a requirement or operational decision remains outside delivered mobile behavior.
- **Unverified** means available evidence does not establish the stated result.

Read the [BRD](../../docs/BRD.md), [PRD](../../docs/PRD.md), [SRS](../../docs/SRS.md), [API v1 plan](../../docs/api-v1-plan.md) and [mobile Scrum plan](../../docs/mobile-app-scrum-plan.md) for the complete requirements. Requirements describe the full product as well as mobile scope. The routes and implementation cited here take precedence over future examples in the plans. The [brand attribution](brand-asset-attribution.md) and [brand verification](issue-211-verification.md) record the approved visual sources. The [Figma file](https://www.figma.com/design/AR5xFhXpihXlGwUZsZBo3c/SWE_Project_Mobile_UIUX?node-id=0-1) and saved frame mappings inform the UI. The requester screens are app-native designs because the inspected beneficiary exports have no requester frames, as recorded in [#142](issue-142-contract-and-design-review.md).

## Traceability

Screen names refer to the mobile journey. Paths in the implementation and test columns are relative to `mobile/`. Test files are representative source coverage, not proof that every scenario was run on a device. API test names refer to `tests/HelpingHands.Api.Tests/`.

| Requirement and use case | Mobile screen and role | API contract | Implementation | Test evidence and status |
| --- | --- | --- | --- | --- |
| BR-03, F-00, FR-042, UC-009, MPR-01–11 | Beneficiary welcome, create account, sign in | POST `/auth/register/beneficiary`, POST `/auth/login`, GET `/auth/me` | `lib/features/auth/`, `lib/features/welcome/` | **Implemented**. `test/features/auth/beneficiary_registration_api_test.dart`, `session_bloc_test.dart`, `create_account_page_test.dart`; API `WorkflowDbTests.Registration.cs`, `WorkflowDbTests.RegistrationAntiforgery.cs` and SRS TC-010 |
| BR-08, F-10, NFR-001–003, UC-007 | Both roles sign in, session expired, profile and sign out | GET `/auth/antiforgery`, POST `/auth/logout`, cookie session and GET `/auth/me` | `lib/core/network/dio_factory.dart`, `lib/features/auth/` | **Implemented**. `test/features/auth/session_api_client_test.dart`, `third_party_requester_session_test.dart`, `session_bloc_test.dart` |
| BR-03, F-03, FR-007–009, UC-003, TC-003 | Beneficiary single-need form, confirmations, progress and receipt | POST `/requests/single-need` with beneficiary ID, description, authority and sharing confirmations | `lib/features/requests/` single-need page, BLoC and repository | **Implemented**. `test/features/requests/single_need_submission_api_test.dart`, `single_need_request_page_test.dart` |
| BR-03, F-03, FR-007–009, UC-003 | Beneficiary multi-need wizard, review, confirmations, progress and receipt | GET `/catalog/current`, POST `/requests` with standard version IDs and quantities | `lib/features/requests/` multi-need page, BLoC and repository | **Implemented**. `test/features/requests/multi_need_bloc_test.dart`, `multi_need_api_test.dart`, `multi_need_page_test.dart`; API `WorkflowDbTests.MultiNeedSubmission.cs` |
| BR-07, F-09–10, FR-031–032, FR-036–037, UC-007, TC-007 | Beneficiary home, own requests, details and history | GET `/requests`, GET `/requests/{id}/progress`, GET `/requests/{id}` and active need history | `lib/features/requests/` requests and request-progress BLoCs, pages and data sources | **Implemented** for authorized projections. `test/features/requests/requests_api_test.dart`, `request_progress_api_test.dart`, `request_progress_page_test.dart`; API `WorkflowDbTests.Progress.cs`, `WorkflowDbTests.Authorization.BeneficiaryIsolation.cs` |
| BR-07, FR-010, FR-031, UC-007 | Beneficiary clarification response | PUT `/requests/{id}` for legacy description or POST `/requests/{id}/needs/{needId}/clarifications` for a need | `lib/features/requests/data/request_progress_remote_data_source.dart` | **Blocked** for protected live writes by missing antiforgery header in this data source. UI and mapping tests exist in `request_progress_api_test.dart` and `request_progress_page_test.dart`. See limitations below. |
| BR-03, F-00, F-03, FR-007–009, UC-003, Phase 2 #142 | Separate requester entry, registration, sign in, person/needs/review and receipt | POST `/auth/register/requester`, GET `/auth/me`, GET `/catalog/current`, POST `/requester/intakes` | `lib/features/auth/`, `lib/features/third_party_requester/` | **Implemented**. `test/features/third_party_requester/requester_intake_bloc_test.dart`, `requester_api_test.dart`, `requester_pages_test.dart`; API `WorkflowDbTests.ThirdPartyIntake.cs` |
| BR-07–08, F-09–10, FR-029–032, FR-036–037, UC-007, TC-007–008 | Requester own submissions, progress, history, cleared evidence and feedback | GET `/requester/requests`, GET `/requester/requests/{id}/progress`, requester feedback and authorized attachment routes | `lib/features/third_party_requester/` workspace, repository and remote data source | **Implemented** in source. `test/features/third_party_requester/requester_api_test.dart`, `requester_pages_test.dart`; API `WorkflowDbTests.ThirdPartyIntake.cs`. Manual cleared-evidence download and known cross-account ID denial remain **unverified** in #142 evidence. |
| NFR-004, NFR-015–019, IR-001–002 | English/Arabic, RTL, labels, errors and safe submission states across both roles | API errors map to localized client states | `lib/l10n/`, `lib/core/theme/`, feature presentation and application directories | **Implemented** in source. [Accessibility review](../../docs/mobile-issue-158-accessibility-review.md) records tested and untested configurations. No full accessibility conformance claim. |
| NFR-002, NFR-008–011, #49, #145 | Deployment and release preparation | Shared HTTPS API, PostgreSQL and private evidence storage | [Release guide](phase-2-release-guide.md), [Flutter workflow](../../.github/workflows/flutter-ci.yml) | **Implemented** CI configuration and build evidence. **Planned** production hosting/distribution decisions; see evidence and gaps below. |

## Use cases and role boundaries

The diagram represents mobile actions. Server-side staff review, referral, capacity and outcome decisions remain web workflows. A requester submits for another person through a distinct account and route. The requester cannot choose a beneficiary ID to impersonate a beneficiary.

```mermaid
flowchart LR
  B[Beneficiary] --> BA
  T[Third-party requester] --> TA
  subgraph Mobile[Helping Hands mobile]
    BA((Register / sign in as beneficiary))
    BS((Submit own need or needs))
    BR((View own requests and progress))
    BC((Respond to active clarification))
    TA((Register / sign in as requester))
    TS((Submit for another person))
    TR((View own submissions and progress))
    TF((Confirm or dispute eligible report))
    BA --> BS
    BA --> BR
    BR --> BC
    TA --> TS
    TA --> TR
    TR --> TF
  end
  B --> BS
  B --> BR
  T --> TS
  T --> TR
  subgraph Web[Web only]
    W((Charity capacity and reports))
    C((Coordinator review and referral))
    A((Administration))
  end
```

Clarification writes have the source-level blocker noted below. Requester feedback records a participant response to an eligible report. A report, its review or a confirmation does not independently prove delivery. Assistance is coordinated outside the app.

## Authentication and session

The client retains cookies in the shared Dio cookie jar for the running app. Passwords are sent to the API for registration or login and are not persisted by the mobile code. Registration and sign-in are separate steps. The API issues antiforgery tokens and checks them on non-GET requests through the API group filter.

```mermaid
sequenceDiagram
  actor U as Mobile user
  participant C as Auth BLoC / repository
  participant D as Dio + cookie jar
  participant A as Shared API
  participant DB as PostgreSQL
  U->>C: Register with role-specific form
  C->>D: Register
  D->>A: GET /auth/antiforgery
  A-->>D: Token, header name and cookie
  D->>A: POST /auth/register/beneficiary or /requester with token
  A->>DB: Validate and create account
  DB-->>A: Persisted result
  A-->>D: Registration response
  D-->>C: Typed result
  C-->>U: Registration confirmation and sign-in action
  U->>C: Sign in
  C->>D: Login and check current user
  D->>A: GET /auth/antiforgery
  D->>A: POST /auth/login with token
  A-->>D: Authentication cookie
  D->>A: GET /auth/me with cookie
  alt Expected active role
    A-->>D: Current user
    D-->>C: Role-specific user
    C-->>U: Open role workspace
  else Unauthorized or wrong role
    C->>D: Clear rejected session
    C-->>U: Sign in or access denied
  end
  U->>C: Sign out
  D->>A: POST /auth/logout with token and cookie
  D->>D: Clear local cookies
```

Source [auth routes](../../src/HelpingHands.Api/Auth/AuthSetup.RoutesAndRegistration.cs), [session data source](../lib/features/auth/data/session_remote_data_source.dart), [beneficiary session repository](../lib/features/auth/data/session_repository_impl.dart) and [requester session repository](../lib/features/auth/data/third_party_requester_session_repository_impl.dart). Session failure must never be presented as an empty request list.

## Beneficiary submission

For a freshly registered beneficiary, the registration response includes account and beneficiary IDs and a reference. The profile hint is bound to the signed-in account. Without that hint the client reads `/beneficiaries` and accepts only one matching display name. That lookup is not proof of linkage. The server checks the beneficiary's linked user ID when creating a request. A missing, ambiguous or unlinked profile can prevent submission.

```mermaid
sequenceDiagram
  actor B as Beneficiary
  participant C as Request BLoC / repository
  participant D as Dio
  participant A as Shared API
  B->>C: Compose and confirm authority and sharing
  opt Multi-need
    C->>D: Load current catalog pages
    D->>A: GET /catalog/current
    A-->>D: Items and next cursor
    D-->>C: Standard versions and components
  end
  opt No matching registration hint
    C->>D: Resolve profile
    D->>A: GET /beneficiaries
    A-->>D: Visible profiles
  end
  C->>D: Submit validated draft
  D->>A: GET /auth/antiforgery
  alt Single need
    D->>A: POST /requests/single-need with token
  else Multi-need
    D->>A: POST /requests with token and version IDs / quantities
  end
  alt Server confirms creation
    A-->>D: 201 request reference and status
    D-->>C: Typed request
    C-->>B: Show confirmed receipt
  else Validation, stale catalog, denied or expired
    A-->>D: 400 / 409 / 403 / 401 / 404
    C-->>B: Explain failure and preserve recoverable input
  else Timeout or uncertain write
    C-->>B: Outcome unconfirmed; check own requests before another write
  end
```

The legacy single-need route records a description; it is not a catalog-standard submission. The multi-need contract requires current published standard versions, unique selections and positive quantities. Both confirmations are sent. There is no verified idempotency key for these beneficiary writes, so the app does not automatically repeat an uncertain submission. See [#146 mapping](multi-need-issue-146.md), [single-need data source](../lib/features/requests/data/single_need_remote_data_source.dart), [multi-need data source](../lib/features/requests/data/multi_need_remote_data_source.dart) and API `WorkflowDbTests.MultiNeedSubmission.cs`.

## Requester submission and follow-up

```mermaid
sequenceDiagram
  actor R as Third-party requester
  participant C as Requester BLoCs / repository
  participant D as Dio
  participant A as Shared API
  R->>C: Enter another person's details, needs and confirmations
  C->>D: Check requester session
  D->>A: GET /auth/me
  A-->>D: Active ThirdPartyRequester role
  D->>A: GET /catalog/current
  A-->>D: Current standards
  C->>D: Submit intake
  D->>A: GET /auth/antiforgery
  D->>A: POST /requester/intakes with token and Idempotency-Key
  alt Valid new intake or same key and payload
    A-->>D: Server ID and reference
    C-->>R: Show confirmed receipt
  else Invalid, unauthorized or changed payload for key
    A-->>D: 400 / 401 / 403 / 409
    C-->>R: Show failure without success
  else Uncertain response
    C-->>R: Keep draft and key for explicit recovery
  end
  R->>C: Open own submissions
  D->>A: GET /requester/requests
  A-->>D: Owner-scoped page
  D->>A: GET /requester/requests/{id}/progress
  alt Owned and authorized
    A-->>D: Requester-safe progress and history
    C-->>R: Display returned fields
  else Unrelated or unavailable
    A-->>D: 404 / 403 / 401 or service failure
    C-->>R: Show access or service state
  end
```

The intake has no client-supplied beneficiary ID. The API checks active role and submitter ownership. Identical intake payload and key can be explicitly resubmitted; a changed payload with the same key conflicts. Other writes are not assumed idempotent.

```mermaid
sequenceDiagram
  actor R as Requester
  participant C as Requester workspace
  participant A as Shared API
  R->>C: Review an eligible report
  C->>A: POST /requester/intakes/{id}/outcomes/{outcomeId}/feedback with CSRF and version
  alt Confirmed response
    A-->>C: Recorded participant feedback
    C-->>R: Refresh authorized progress
  else Conflict or uncertain result
    A-->>C: 409 or response unavailable
    C-->>R: Refresh before another action
  end
```

Requester prior-help uploads and authorized downloads use separate routes. Only requester-cleared outcome evidence from an approved organization is returned for requester access. The server enforces access independently of any client check. See [requester data source](../lib/features/third_party_requester/data/third_party_requester_remote_data_source.dart), [intake routes](../../src/HelpingHands.Api/Features/Requests/ThirdPartyIntakeRoutes.cs), [API requester status](../../docs/third-party-requester-api-status.md) and [#142 review](issue-142-contract-and-design-review.md).

## Beneficiary reads and clarification

```mermaid
sequenceDiagram
  actor B as Beneficiary
  participant C as Requests / progress BLoCs
  participant A as Shared API
  B->>C: Open own requests
  C->>A: GET /requests with cookie and pagination
  alt Authorized list
    A-->>C: Visible requests and optional next cursor
    C-->>B: Show results or genuine empty list
    B->>C: Open request
    C->>A: GET /requests/{id}/progress and GET /requests/{id}
    A-->>C: Authorized progress, history and version
    opt Need currently requires clarification
      C->>A: GET /requests/{id}/needs/{needId}/history
      A-->>C: Permitted clarification reason
    end
    C-->>B: Show status, quantities and available history
  else Expired, denied or unavailable
    A-->>C: 401 / 403 / 404 / service failure
    C-->>B: Show failure or sign-in route
  end
```

The [progress projection](../../src/HelpingHands.Api/Features/Progress/RequestProgressContracts.cs) exposes recorded needs, assignments, participant reports and permitted events. Beneficiary views omit private evidence, staff identities and staff-only reasons, and omit outcome review history. The [#147 mapping](issue-147-contract-and-screen-mapping.md) describes the remaining differences from the frames.

**Clarification write limitation.** The [client](../lib/features/requests/data/request_progress_remote_data_source.dart) calls PUT or POST without a token header. [Program.cs](../../src/HelpingHands.Api/Program.cs) applies [AntiforgeryFilter](../../src/HelpingHands.Api/Auth/AntiforgeryFilter.cs) to the API group. The shared [Dio factory](../lib/core/network/dio_factory.dart) adds cookies but no antiforgery interceptor. The source therefore indicates a missing-token 400 for these writes. This is a source review finding, not a live result from this documentation task. A future mobile change should obtain the API token and attach its returned header on both writes, then test the protected path. The legacy response replaces the description; the multi-need response uses an explanation and version. Neither supplies a general reopen operation for unresolved needs.

## Feature and component model

The following is a simplified class view of existing seams. The application composition root supplies repositories and Dio; feature BLoCs expose state to presentation widgets. The data layer maps API JSON into domain models.

```mermaid
classDiagram
  class HelpingHandsApp
  class SessionBloc
  class SessionRepository
  class SessionRepositoryImpl
  class SessionRemoteDataSource
  class CreateAccountBloc
  class BeneficiaryRegistrationRepository
  class BeneficiaryRegistrationRepositoryImpl
  class BeneficiaryRegistrationRemoteDataSource
  class BeneficiaryRegistrationRepository
  class RequestsBloc
  class RequestsRepository
  class RequestsRepositoryImpl
  class RequestsRemoteDataSource
  class SingleNeedSubmissionBloc
  class SingleNeedSubmissionRepository
  class SingleNeedSubmissionRepositoryImpl
  class SingleNeedRemoteDataSource
  class MultiNeedBloc
  class MultiNeedRepository
  class MultiNeedRepositoryImpl
  class MultiNeedRemoteDataSource
  class RequestProgressBloc
  class RequestProgressRepository
  class RequestProgressRepositoryImpl
  class RequestProgressRemoteDataSource
  class ThirdPartyRequesterSessionBloc
  class ThirdPartyRequesterSessionRepository
  class ThirdPartyRequesterSessionRepositoryImpl
  class RequesterIntakeBloc
  class RequesterWorkspaceBloc
  class ThirdPartyRequesterRepository
  class ThirdPartyRequesterRepositoryImpl
  class ThirdPartyRequesterRemoteDataSource
  class Dio
  HelpingHandsApp --> SessionBloc
  HelpingHandsApp --> RequestsBloc
  HelpingHandsApp --> RequesterWorkspaceBloc
  SessionBloc --> SessionRepository
  SessionRepository <|.. SessionRepositoryImpl
  SessionRepositoryImpl --> SessionRemoteDataSource
  SessionRemoteDataSource --> Dio
  CreateAccountBloc --> BeneficiaryRegistrationRepository
  BeneficiaryRegistrationRepository <|.. BeneficiaryRegistrationRepositoryImpl
  BeneficiaryRegistrationRepositoryImpl --> BeneficiaryRegistrationRemoteDataSource
  BeneficiaryRegistrationRemoteDataSource --> Dio
  RequestsBloc --> RequestsRepository
  RequestsRepository <|.. RequestsRepositoryImpl
  RequestsRepositoryImpl --> RequestsRemoteDataSource
  RequestsRemoteDataSource --> Dio
  SingleNeedSubmissionBloc --> SingleNeedSubmissionRepository
  SingleNeedSubmissionRepository <|.. SingleNeedSubmissionRepositoryImpl
  SingleNeedSubmissionRepositoryImpl --> SingleNeedRemoteDataSource
  SingleNeedRemoteDataSource --> Dio
  MultiNeedBloc --> MultiNeedRepository
  MultiNeedRepository <|.. MultiNeedRepositoryImpl
  MultiNeedRepositoryImpl --> MultiNeedRemoteDataSource
  MultiNeedRemoteDataSource --> Dio
  RequestProgressBloc --> RequestProgressRepository
  RequestProgressRepository <|.. RequestProgressRepositoryImpl
  RequestProgressRepositoryImpl --> RequestProgressRemoteDataSource
  RequestProgressRemoteDataSource --> Dio
  ThirdPartyRequesterSessionBloc --> ThirdPartyRequesterSessionRepository
  ThirdPartyRequesterSessionRepository <|.. ThirdPartyRequesterSessionRepositoryImpl
  ThirdPartyRequesterSessionRepositoryImpl --> SessionRemoteDataSource
  RequesterIntakeBloc --> ThirdPartyRequesterRepository
  RequesterWorkspaceBloc --> ThirdPartyRequesterRepository
  ThirdPartyRequesterRepository <|.. ThirdPartyRequesterRepositoryImpl
  ThirdPartyRequesterRepositoryImpl --> ThirdPartyRequesterRemoteDataSource
  ThirdPartyRequesterRemoteDataSource --> Dio
```

See [composition root](../lib/app/app.dart), [auth](../lib/features/auth/), [requests](../lib/features/requests/), [requester](../lib/features/third_party_requester/) and [theme](../lib/core/theme/). Diagram omits some intermediate repository implementations and UI widgets for readability.

## Architecture and deployment boundaries

```mermaid
flowchart LR
  subgraph Clients[Mobile clients]
    AND[Android Flutter]
    IOS[iOS Flutter]
  end
  AND -->|HTTPS, cookies and CSRF| API[ASP.NET Core shared API]
  IOS -->|HTTPS, cookies and CSRF| API
  WEB[React web client] --> API
  API --> DB[(PostgreSQL)]
  API --> STORE[(Private evidence storage)]
  subgraph CI[GitHub Actions]
    CHECK[Format, analysis and tests]
    AB[Android debug APK build]
    IB[Unsigned iOS build on macOS]
    CHECK --> AB
    CHECK --> IB
  end
  REPO[Source revision] --> CHECK
  AB --> LOG[Build summaries and hashes]
  IB --> LOG
```

The clients never access PostgreSQL or evidence storage directly. The local demo uses a disposable API, database and storage. [#49](https://github.com/Bola-j/Helping-Hands/issues/49) tracks hosting and operational decisions. Production domain, provider, secrets, backup and restore procedures remain subject to owner decisions. Do not interpret local builds as a deployed service. The [release guide](phase-2-release-guide.md) describes build numbers, protected signing inputs and the lack of uploaded distributable artifacts.

## Evidence, gaps and review

| Item | Status | Evidence and limits |
| --- | --- | --- |
| #142 requester | **Implemented** | [PR #223](https://github.com/Bola-j/Helping-Hands/pull/223) and [contract review](issue-142-contract-and-design-review.md). That review records isolated live Android/iOS registration, submission and own-list/progress, plus remaining evidence UI and known cross-account live denial gaps. |
| #146 multi-need | **Implemented** | [Contract mapping](multi-need-issue-146.md) and API multi-need tests. Catalog changes can invalidate selections; refresh and reselect rather than inventing a version. |
| #147 progress/history | **Implemented** for returned fields | [Contract mapping](issue-147-contract-and-screen-mapping.md). No staff-only reasons, private evidence or complete outcome-review timeline in beneficiary projections. Clarification write limitation above is **blocked** pending mobile correction and verification. |
| #145 CI | **Implemented** | [Run 81](https://github.com/Bola-j/Helping-Hands/actions/runs/49783582369) and [post-merge run 83](https://github.com/Bola-j/Helping-Hands/actions/runs/49785327258) record passing checks. [Release guide](phase-2-release-guide.md) explains build evidence, unsigned iOS and no uploaded artifacts. CI success does not establish device interaction or distribution. |
| Native smoke | **Implemented** test; historical verification only | [Phase 2 smoke test](../integration_test/phase_2_release_smoke_test.dart) uses isolated fictional data. [#156 evidence](issue-156-verification.md) and [release guide](phase-2-release-guide.md) describe platform coverage. No device or live API tests were run for this documentation change. |
| Deployment and distribution | **Planned / unverified** | [#49](https://github.com/Bola-j/Helping-Hands/issues/49) and [release guide](phase-2-release-guide.md). Signing, hosted environment and course acceptance of beta distribution need owner confirmation. |
| Review of this document | **Unverified** | Prepared for team review. No reviewer approval has been recorded here. |

The API's [visibility queries](../../src/HelpingHands.Api/Features/Requests/RequestAuthorizationQueries.cs) are the security boundary. API tests include beneficiary isolation, requester role revocation, idempotent intake and disputed-outcome handling. Those test definitions are distinct from live mobile checks. Unknown writes require reconciliation, and the UI must not assert success from a timeout. No automatic offline synchronization or staff mobile workflows are in scope.
