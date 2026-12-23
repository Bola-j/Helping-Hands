# Helping Hands — System Modeling

These are the project diagrams from `docs/models.md`. Each section explains the diagram, where it applies and how to interpret it. Mermaid diagrams render in viewers that support Mermaid. The text sketches are simplified reading guides.

## Use case overview

**Question — Who does what?**

```text
Beneficiary → Submit request
Coordinator → Review / match / close
Charity → Report outcome
```

The use case model connects actors to actions across the whole platform. For example, the coordinator assigns a portion and the charity reports its outcome.

### Project diagram

```mermaid
flowchart LR
 beneficiary[Beneficiary] --> beneficiarySignup([UC-009 Beneficiary signup and linked profile])
 charity[Charity representative] --> charitySignup([UC-009 Charity signup and pending application])
 charitySignup --> charityReview([UC-001 Coordinator reviews application])
 coordinator[Coordinator] --> charityReview
 requester[Beneficiary / third-party requester] --> submit([UC-003 Submit and review request])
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
```


## Activity: review, referral and follow-up

**Question — What steps and decisions happen?**

```text
Submit → Review → Assign → Report → Review outcome → Close
                 ↳ Clarification or rejection
```

The activity model follows the request through decisions. The full diagram includes partial fulfillment and proposed release or dispute paths.

### Project diagram

```mermaid
flowchart TD
 A[Submit request] --> B[Coordinator reviews]
 B -->|Clarification| A
 B -->|Decline with reason| Z[Record decision]
 B -->|Accept| C{Mixed needs?}
 C -->|Yes| D[Create linked categorized requests]
 C -->|No| E[Select categorized request]
 D --> E
 E --> F[Assign available unassigned portion]
 F --> G[Recipient provides support outside platform]
 G --> H[Submit outcome and evidence]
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


## Sequence: concurrent assignment (proposed)

**Question — Who communicates with whom?**

```text
Coordinator → API → PostgreSQL
Coordinator ← API ← Current totals
```

This proposed sequence shows the order of messages when assigning a quantity. The API reads current totals and records an available assignment.

### Project diagram

```mermaid
sequenceDiagram
 actor C as Coordinator
 participant API as API
 participant DB as PostgreSQL
 C->>API: Assign quantity to approved recipient
 API->>DB: Begin transaction; lock request allocation
 API->>DB: Read need, accepted fulfillment and active assignments
 DB-->>API: Current totals
 alt Quantity is available
 API->>DB: Record referral and decision; commit
 API-->>C: Assignment recorded
 else Exceeds unassigned need or stale state
 API->>DB: Roll back
 API-->>C: Conflict; refresh current totals
 end
```


## Request state model

**Question — How does the request change?**

```text
Submitted → In review → Fully accepted / Partially accepted / Fully rejected
In review → Clarification needed → In review
```

The state diagram shows review states. Acceptance of a request is separate from delivery and final closure.

### Project diagram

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


## Monolithic component design

**Question — How are the parts connected?**

```text
React web ─┐
           ├→ .NET API → PostgreSQL
Flutter ───┘          → File storage
```

The website and mobile app communicate with one API. The API uses PostgreSQL for records and file storage for evidence.

### Project diagram

```mermaid
flowchart LR
 Web[React JS browser website] -->|HTTPS JSON| API
 Mobile[Flutter mobile app] -->|HTTPS JSON| API
 subgraph API[One ASP.NET Core API application]
 Auth[Authentication and authorization]
 Cases[Requests and referrals]
 Registry[Participant approval]
 Evidence[Evidence and outcome review]
 Audit[Decision history and logging]
 end
 API --> SQL[(PostgreSQL - future)]
 API --> Files[Protected file storage - future]
```


## Data diagrams

The project also has a [conceptual EER diagram](../../work/helping-hands/docs/diagrams/conceptual-eer.drawio) and a [relational schema](../../work/helping-hands/docs/diagrams/relational-schema.drawio). Open the original files in diagrams.net to see the full diagrams.

```text
Request 1 ── many Needs
Need    1 ── many Referrals
Referral ── reported Outcomes
```

This simplified sketch shows how requests, needs, referrals and outcomes relate. The full diagrams contain additional entities and relationships. Some project models describe proposed behavior, so confirm implementation separately.
