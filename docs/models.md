# Helping Hands system models

**Version:** 1.6 (Phase 2 reconciled) | **Status:** Supporting models for [SRS v1.6](SRS.md). Diagrams describe system design and target behavior using editable Mermaid syntax; proposed database mappings and physical constraints are detailed in [database design](database-design.md).

The [conceptual EER](diagrams/conceptual-eer.drawio) and [relational schema](diagrams/relational-schema.drawio) show the database design on one canvas each. The [P1-09 signup sequence](diagrams/registration-sequence.drawio) shows the beneficiary and charity registration flows.

---

## 1. System Context

```mermaid
flowchart LR
 B[Beneficiary] -->|requests, evidence & updates| H[Helping Hands Coordination Platform]
 T[Third-party requester] -->|on-behalf requests & updates| H
 A[Platform administrator] -->|platform access administration| H
 C[Platform coordinator] -->|charity approval, review, matching & referrals| H
 H <-->|capacity, assigned referrals & evidence| P[Approved charity or contributor]
 H -->|welcome & reminder emails| M[Mailpit / Gmail SMTP]
 P -.->|goods, money or services outside platform| B
```

---

## 2. Use Case Diagram

```mermaid
flowchart LR
 beneficiary[Beneficiary] --> beneficiarySignup([UC-009 Beneficiary signup and linked profile])
 charity[Charity representative] --> charitySignup([UC-009 Charity signup and pending application])
 charitySignup --> charityReview([UC-001 Coordinator reviews application])
 coordinator[Coordinator] --> charityReview
 requester[Beneficiary / Third-party requester] --> submit([UC-003 Submit and review request])
 coordinator --> submit
 individual[Individual contributor applicant] --> contributor([UC-002 Review contributor registration])
 coordinator --> contributor
 coordinator --> review([UC-004 Split mixed request])
 coordinator --> assign([UC-005 Refer and assign portions])
 provider[Approved charity / contributor] --> outcome([UC-006 Submit outcome and evidence])
 coordinator --> outcome
 coordinator --> follow([UC-008 Follow up and close])
 requester --> progress([UC-007 View authorized progress])
 provider --> progress
 beneficiary --> searchNotif([UC-010 Search/filter requests & Notification Center])
 beneficiary --> profileUpload([UC-011 Edit profile & attach supporting files])
 thirdParty[Third-party requester] --> thirdPartyReq([UC-012 On-behalf request workflow - API done / Web open])
```

---

## 3. UML Class Diagram (Domain Model)

```mermaid
classDiagram
 class User {
   +UUID id
   +String displayName
   +String email
   +String passwordHash
   +String role
   +Boolean isActive
 }
 class BeneficiaryProfile {
   +UUID id
   +String referenceCode
   +String contactDetails
   +Boolean isFamily
 }
 class CharityApplication {
   +UUID id
   +String referenceCode
   +String organizationName
   +String organizationEmail
   +String status
   +String registrationInformation
 }
 class ServiceCategory {
   +UUID id
   +String name
   +String currentVersion
 }
 class StandardVersion {
   +UUID id
   +String versionLabel
   +String components
   +Boolean isImmutable
 }
 class CharityCapacity {
   +UUID id
   +Int availableQuantity
   +Date cairoDay
   +Boolean isCurrent
 }
 class AssistanceRequest {
   +UUID id
   +String referenceCode
   +String status
   +Boolean authorityConfirmed
   +DateTime submittedAt
 }
 class RequestNeed {
   +UUID id
   +String category
   +Int quantity
   +String reviewDecision
   +String reason
 }
 class Referral {
   +UUID id
   +Int assignedQuantity
   +String status
   +DateTime assignedAt
 }
 class OutcomeReport {
   +UUID id
   +String description
   +Int reportedQuantity
   +String reviewStatus
   +DateTime reviewedAt
 }
 class EvidenceAttachment {
   +UUID id
   +String fileName
   +String contentType
   +Long sizeBytes
   +String storageKey
 }
 class DecisionHistory {
   +UUID id
   +String action
   +String reason
   +DateTime timestamp
 }

 User "1" -- "0..1" BeneficiaryProfile : owns
 User "1" -- "0..*" CharityApplication : represents
 BeneficiaryProfile "1" -- "0..*" AssistanceRequest : submits
 AssistanceRequest "1" *-- "1..*" RequestNeed : contains
 RequestNeed "*" --> "1" StandardVersion : references
 ServiceCategory "1" *-- "1..*" StandardVersion : versions
 CharityApplication "1" -- "0..*" CharityCapacity : reports
 CharityCapacity "*" --> "1" StandardVersion : specifies
 RequestNeed "1" -- "0..*" Referral : split into
 CharityApplication "1" -- "0..*" Referral : assigned to
 Referral "1" *-- "0..*" OutcomeReport : has
 OutcomeReport "1" *-- "0..*" EvidenceAttachment : attaches
 AssistanceRequest "1" *-- "0..*" EvidenceAttachment : supporting docs
 AssistanceRequest "1" -- "0..*" DecisionHistory : audits
 User "1" -- "0..*" DecisionHistory : records
```

---

## 4. Activity Diagrams

### 4.1 Registration and approval

```mermaid
flowchart TD
 A[Charity representative uses charity signup] --> B[Create account, membership and pending application]
 B --> C[Application remains inactive & send welcome email]
 C --> D{Coordinator review in P1-16}
 D -->|Approve| E[Activate eligible charity]
 D -->|Reject| F[Record rejection with reason]
 D -->|Leave pending| C
```

Beneficiaries use a separate signup route (`/api/v1/auth/register/beneficiary`) that creates an account and linked beneficiary profile (`BEN` reference). Charity signup creates a pending application (`REC` reference); it does not approve or activate the charity. Both routes enforce password requirements, confirmation, and antiforgery protection (`#242`, `#255`), and trigger a welcome email (`#229`).

### 4.2 Review, referral and follow-up

```mermaid
flowchart TD
 A[Submit request] --> B[Coordinator reviews each need]
 B -->|Clarification| A
 B -->|Decline with reason| Z[Record decision]
 B -->|Accept| C{Mixed needs?}
 C -->|Yes| D[Create linked categorized needs]
 C -->|No| E[Select categorized need]
 D --> E
 E --> F[Assign available unassigned portion]
 F --> G[Recipient provides support outside platform]
 G --> H[Submit outcome and private evidence]
 H --> I{Coordinator review}
 I -->|Clarification or dispute| H
 I -->|Accept partial| J[Record accepted portion; keep rest unresolved]
 I -->|Accept full| K[Complete referral]
 J --> L{Release undelivered portion?}
 L -->|Yes| M[Release; retain referral history]
 M --> P{Unassigned need available?}
 P -->|Yes| F
 P -->|No| Q[Wait or follow up on assigned portions]
 Q --> G
 L -->|No| G
 K --> N{All needs fulfilled?}
 N -->|Yes| O[Coordinator explicitly closes completed request]
 N -->|No| P
```

If work stops with unmet need, the coordinator may close the request unresolved with a reason. A partial outcome cannot itself complete an entire referral. Late-dispute handling freezes allocation on the affected request pending coordinator resolution and audited correction.

---

## 5. Sequence Diagrams

### 5.1 Concurrent assignment (PostgreSQL locking)

```mermaid
sequenceDiagram
 actor C as Coordinator
 participant API as ASP.NET Core API
 participant DB as PostgreSQL
 C->>API: Assign quantity to approved recipient
 API->>DB: Begin transaction and lock request & capacity rows
 API->>DB: Read need, accepted fulfillment and active assignments
 DB-->>API: Current totals
 alt Quantity is available
 API->>DB: Record referral and decision, then commit
 API-->>C: Assignment recorded
 else Exceeds unassigned need or stale state
 API->>DB: Roll back
 API-->>C: Conflict - refresh current totals
 end
```

### 5.2 Evidence review and partial delivery

```mermaid
sequenceDiagram
 actor P as Referral recipient
 actor C as Coordinator
 participant API as ASP.NET Core API
 participant Files as SeaweedFS S3 (Private)
 participant DB as PostgreSQL
 P->>API: Submit reported portion and evidence
 API->>Files: Validate and store protected file
 API->>DB: Record outcome and evidence metadata
 C->>API: Review outcome
 alt Clarification or dispute
 API->>DB: Record unresolved review and reason
 else Accept partial
 API->>DB: Record accepted quantity and partial status
 API-->>C: Referral incomplete - rest remains assigned until released
 else Accept report completing the assigned portion cumulatively
 API->>DB: Record accepted outcome and complete referral
 end
```


## 6. State Diagrams

### 6.1 Request state model

```mermaid
stateDiagram-v2
 [*] --> Submitted
 Submitted --> InReview: coordinator reviews a need
 Submitted --> Clarification: clarification requested
 Submitted --> FullyAccepted: only need accepted
 Submitted --> FullyRejected: only need rejected
 InReview --> Clarification: clarification requested
 Clarification --> InReview: beneficiary responds
 InReview --> FullyAccepted: every need accepted
 InReview --> PartiallyAccepted: accepted and rejected needs
 InReview --> FullyRejected: every need rejected
```

### 6.2 Referral state model

```mermaid
stateDiagram-v2
 [*] --> Assigned
 Assigned --> Reported: outcome and evidence submitted
 Assigned --> Declined: recipient declines
 Reported --> ClarificationNeeded: insufficient or disputed
 ClarificationNeeded --> Reported: revised evidence
 Reported --> PartiallyFulfilled: coordinator accepts partial outcome
 PartiallyFulfilled --> Reported: further outcome submitted
 PartiallyFulfilled --> PartiallyFulfilled: coordinator releases undelivered portion
 Assigned --> Released: coordinator releases undelivered portion
 Declined --> Released: coordinator releases undelivered portion
 Reported --> Completed: assigned portion fulfilled and accepted cumulatively
```

---

## 7. Architecture & Deployment Diagram (Phase 2)

```mermaid
flowchart LR
 Web[React JS Web App\nAdmin / Charity / Requester] -->|HTTPS JSON + Antiforgery| API
 Mobile[Flutter Mobile App\nBeneficiary RTL/LTR] -->|HTTPS JSON| API
 subgraph API[ASP.NET Core .NET 10 Monolith API]
 Auth[Auth, RBAC & Rate Limiting]
 Cases[Requests, Needs & Referrals]
 Registry[Charity Approval & Capacity]
 Evidence[Evidence & Outcome Review]
 Reminders[Daily Cairo Reminders & Welcome Email]
 Audit[Decision History & Logging]
 end
 API --> SQL[(PostgreSQL 17)]
 API --> Files[(SeaweedFS Private S3)]
 API --> SMTP[Mailpit Local / Gmail SMTP TLS]
```

> **Note:** The legacy Expo prototype has been removed. The React JavaScript web client (`#209`, `#210`) and Flutter mobile app (`#158`, `#159`, `#211`) connect to the single ASP.NET Core .NET 10 API. Live fictional demo is hosted at `https://hh-live.belgiumcentral.cloudapp.azure.com` (automated three-host deployment remains tracked under `#51`, `#62`, `#63`, `#227`, `#228`).
