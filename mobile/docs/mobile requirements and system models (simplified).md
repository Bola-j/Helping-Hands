# Mobile requirements and system models (simplified)

This guide explains how the Helping Hands mobile app works in everyday language.
For requirement numbers, API routes, tests and evidence, see the
[technical guide](requirements-and-system-models.md).

Helping Hands helps people coordinate assistance. People and organizations
arrange assistance outside the app. A report or its review does not prove
that assistance was delivered.

## 1. Who uses the mobile app?

```mermaid
flowchart TD
  B[Beneficiary] --> B1[Create an account or sign in]
  B1 --> B2[Send a request for yourself]
  B1 --> B3[See your requests and updates]
  T[Third-party requester] --> T1[Create a separate account or sign in]
  T1 --> T2[Send a request for someone else]
  T1 --> T3[See requests you submitted]
  T3 --> T4[Respond to an eligible report]
  W[Charities, coordinators and administrators] --> W1[Use the website for their work]
```

A beneficiary and a third-party requester use separate account types. The
app does not let a requester sign in as a beneficiary. The service decides
which records each person can see.

## 2. How does signing in work?

```mermaid
sequenceDiagram
  actor U as Person
  participant M as Mobile app
  participant S as Helping Hands service
  U->>M: Enter account details
  M->>S: Send sign-in details securely
  S-->>M: Confirm session or reject sign-in
  alt Sign-in accepted
    M->>S: Ask which account is signed in
    S-->>M: Return account type
    M-->>U: Open the matching home screen
  else Sign-in rejected
    M-->>U: Show a sign-in message
  end
```

Account creation happens before sign-in. Signing out ends the local session.
If the session expires, the app asks the person to sign in again.

## 3. How does a beneficiary send a request?

```mermaid
sequenceDiagram
  actor B as Beneficiary
  participant M as Mobile app
  participant S as Helping Hands service
  B->>M: Describe a need or choose needs
  opt Choosing from the catalog
    M->>S: Ask for current choices
    S-->>M: Return available choices
  end
  B->>M: Confirm authority and necessary sharing
  M->>S: Send the request
  alt Request saved
    S-->>M: Return request number and status
    M-->>B: Show confirmation
  else Request rejected or connection lost
    M-->>B: Explain the problem or uncertain result
  end
```

The app shows a successful submission only after the service confirms it.
If the connection is lost during submission, check your requests before
sending again. A single-need form records a description. The multi-need form
uses current catalog choices and quantities.

## 4. How does a third-party requester send a request?

```mermaid
sequenceDiagram
  actor R as Requester
  participant M as Mobile app
  participant S as Helping Hands service
  R->>M: Enter details for another person
  R->>M: Choose needs and confirm authority and sharing
  M->>S: Submit the intake
  alt Service confirms
    S-->>M: Return a request number
    M-->>R: Show the receipt
    R->>M: Open your submissions
    M->>S: Ask for your requests
    S-->>M: Return permitted records
  else Result is uncertain
    M-->>R: Explain how to check or retry safely
  end
```

The service checks ownership. The requester can see their own submissions and
eligible reports. An intake can be explicitly retried with the same saved
request key and details. Other actions may need a fresh check before retrying.

## 5. How do updates and history work?

```mermaid
sequenceDiagram
  actor B as Beneficiary
  participant M as Mobile app
  participant S as Helping Hands service
  B->>M: Open My Requests
  M->>S: Ask for your requests
  S-->>M: Return permitted requests
  B->>M: Open one request
  M->>S: Ask for its progress
  alt Access allowed
    S-->>M: Return available updates
    M-->>B: Show status and history
  else Access denied or service unavailable
    M-->>B: Show a clear error
  end
```

The app shows only the history provided by the service. A report is a
participant's account of events. A coordinator's review is a separate action.
Private evidence and staff-only reasons are not shown to beneficiaries.

The clarification response screen exists, but its protected write currently
lacks a required security token in the mobile code. Its live success is
blocked pending a mobile fix and verification. The app cannot reopen every
unresolved need.

## 6. What happens inside the app?

```mermaid
flowchart LR
  U[Person taps a screen] --> M[Screen gathers input]
  M --> C[App manages loading and errors]
  C --> D[App sends a secure request]
  D --> S[Helping Hands service]
  S --> D
  D --> C
  C --> M
```

The screen shows what is happening. The app's state manager handles loading,
success and errors. Its data layer talks to the service and translates replies
into information the screen can display. The technical guide names these
parts and their Flutter files.

## 7. Where does the information live?

```mermaid
flowchart TD
  A[Android app] --> S[Helping Hands service]
  I[iPhone app] --> S
  W[Website] --> S
  S --> D[Database of accounts and requests]
  S --> E[Private evidence storage]
  C[Automated checks] --> B[Android and unsigned iOS builds]
  B --> L[Build results and logs]
```

The apps and website contact the service. Only the service accesses the
database and private evidence storage. Automated builds check the code and
produce build results. A successful build does not mean the app was published
to an app store.

## 8. What is still uncertain?

- The technical guide records which features have code and which checks were
  actually run.
- Hosting, release signing and the course's distribution decision require
  confirmation from the team.
- Some requester evidence and cross-account device checks remain unverified.
- This guide is ready for review. Team approval has not been recorded here.

## Compact

Each feature has its own title and yellow note. The function name is the
server handler that receives the request. Mobile notes also name the Flutter
method that makes the call. The app or website calls the HTTP
route shown in the note, and the service runs the named function. Routes below
are relative to /api/v1. A screen can use several functions.

### Who can do each action?

```mermaid
flowchart TB
  subgraph M["Mobile app"]
    direction LR
    MA1["Beneficiary"] --> MF1(("Create beneficiary account"))
    MF1 -.-> MN1["Creates the account and linked profile.<br/>Function: RegisterBeneficiary<br/>POST /auth/register/beneficiary"]
    MA1["Beneficiary"] --> MF2(("Sign in"))
    MF2 -.-> MN2["Checks the account details.<br/>Function: Login<br/>POST /auth/login"]
    MA1["Beneficiary"] --> MF3(("Check signed-in account"))
    MF3 -.-> MN3["Returns the current account.<br/>Function: GetCurrentUser<br/>GET /auth/me"]
    MA1["Beneficiary"] --> MF4(("Sign out"))
    MF4 -.-> MN4["Ends the server session.<br/>Function: Logout<br/>POST /auth/logout"]
    MA1["Beneficiary"] --> MF5(("Send one need"))
    MF5 -.-> MN5["Saves a description after the required confirmations.<br/>Function: CreateSingleNeedRequest<br/>POST /requests/single-need"]
    MA1["Beneficiary"] --> MF6(("View current choices"))
    MF6 -.-> MN6["Loads published choices.<br/>Function: CurrentCatalog<br/>GET /catalog/current"]
    MA1["Beneficiary"] --> MF7(("Send selected needs"))
    MF7 -.-> MN7["Saves selected standard versions and quantities.<br/>Function: CreateRequest<br/>POST /requests"]
    MA1["Beneficiary"] --> MF8(("List own requests"))
    MF8 -.-> MN8["Returns requests visible to the account.<br/>Function: ListRequests<br/>GET /requests"]
    MA1["Beneficiary"] --> MF9(("Read request progress"))
    MF9 -.-> MN9["Returns permitted progress and history.<br/>Function: GetRequestProgress<br/>GET /requests/{id}/progress"]
    MA1["Beneficiary"] --> MF10(("Read request details"))
    MF10 -.-> MN10["Returns details including the current version.<br/>Function: GetRequest<br/>GET /requests/{id}"]
    MA1["Beneficiary"] --> MF11(("Read clarification question"))
    MF11 -.-> MN11["Returns permitted history for the need.<br/>Function: NeedHistory<br/>GET /requests/{id}/needs/{needId}/history"]
    MA1["Beneficiary"] --> MF12(("Answer a multi-need question"))
    MF12 -.-> MN12["The mobile write lacks a required security token.<br/>Function: ClarifyNeed<br/>POST /requests/{id}/needs/{needId}/clarifications"]
    MA1["Beneficiary"] --> MF13(("Update a legacy description"))
    MF13 -.-> MN13["Replaces the description; the mobile write lacks a required security token.<br/>Function: UpdateRequest<br/>PUT /requests/{id}"]
    MA2["Requester"] --> MF14(("Create requester account"))
    MF14 -.-> MN14["Creates a separate requester account.<br/>Function: RegisterThirdPartyRequester<br/>POST /auth/register/requester"]
    MA2["Requester"] --> MF15(("Sign in as requester"))
    MF15 -.-> MN15["Checks credentials; the app then checks the requester role.<br/>Function: Login<br/>POST /auth/login"]
    MA2["Requester"] --> MF16(("Submit for another person"))
    MF16 -.-> MN16["Saves the intake with authority and sharing confirmations.<br/>Function: CreateThirdPartyIntake<br/>POST /requester/intakes"]
    MA2["Requester"] --> MF17(("List own submissions"))
    MF17 -.-> MN17["Returns only the requester’s submissions.<br/>Function: ListThirdPartyRequests<br/>GET /requester/requests"]
    MA2["Requester"] --> MF18(("Read submission progress"))
    MF18 -.-> MN18["Returns the requester-safe view.<br/>Function: GetThirdPartyProgress<br/>GET /requester/requests/{id}/progress"]
    MA2["Requester"] --> MF19(("Attach prior-help evidence"))
    MF19 -.-> MN19["Adds permitted evidence to an existing intake.<br/>Function: UploadPriorHelp<br/>POST /requester/intakes/{id}/prior-help-attachments"]
    MA2["Requester"] --> MF20(("Download prior-help evidence"))
    MF20 -.-> MN20["Returns evidence only when access is allowed.<br/>Function: DownloadPriorHelp<br/>GET /prior-help-attachments/{id}/content"]
    MA2["Requester"] --> MF21(("Download cleared outcome evidence"))
    MF21 -.-> MN21["The service checks clearance and ownership.<br/>Function: DownloadAttachment<br/>GET /attachments/{id}/content"]
    MA2["Requester"] --> MF22(("Confirm an eligible report"))
    MF22 -.-> MN22["Records a confirmation separately from the report.<br/>Function: CreateRequesterFeedback<br/>POST /requester/intakes/{id}/outcomes/{outcomeId}/feedback"]
    MA2["Requester"] --> MF23(("Dispute an eligible report"))
    MF23 -.-> MN23["Records a disagreement with a reason.<br/>Function: CreateRequesterFeedback<br/>POST /requester/intakes/{id}/outcomes/{outcomeId}/feedback"]
    class MN1,MN2,MN3,MN4,MN5,MN6,MN7,MN8,MN9,MN10,MN11,MN12,MN13,MN14,MN15,MN16,MN17,MN18,MN19,MN20,MN21,MN22,MN23 sticky;
  end
  subgraph W["Website"]
    direction LR
    WA1["Visitor"] --> WF1(("Create beneficiary account"))
    WF1 -.-> WN1["Creates a beneficiary account.<br/>Function: RegisterBeneficiary<br/>POST /auth/register/beneficiary"]
    WA1["Visitor"] --> WF2(("Create charity account"))
    WF2 -.-> WN2["Creates a charity application for review.<br/>Function: RegisterCharity<br/>POST /auth/register/charity"]
    WA1["Visitor"] --> WF3(("Sign in"))
    WF3 -.-> WN3["Checks the account details.<br/>Function: Login<br/>POST /auth/login"]
    WA1["Visitor"] --> WF4(("Check signed-in account"))
    WF4 -.-> WN4["Returns the account and roles.<br/>Function: GetCurrentUser<br/>GET /auth/me"]
    WA1["Visitor"] --> WF5(("Sign out"))
    WF5 -.-> WN5["Ends the session.<br/>Function: Logout<br/>POST /auth/logout"]
    WA2["Beneficiary"] --> WF6(("Send selected needs"))
    WF6 -.-> WN6["Saves the confirmed needs.<br/>Function: CreateRequest<br/>POST /requests"]
    WA2["Beneficiary"] --> WF7(("List own requests"))
    WF7 -.-> WN7["Returns visible requests.<br/>Function: ListRequests<br/>GET /requests"]
    WA2["Beneficiary"] --> WF8(("Read progress"))
    WF8 -.-> WN8["Returns permitted updates.<br/>Function: GetRequestProgress<br/>GET /requests/{id}/progress"]
    WA2["Beneficiary"] --> WF9(("Answer a need question"))
    WF9 -.-> WN9["Records an explanation for an active question.<br/>Function: ClarifyNeed<br/>POST /requests/{id}/needs/{needId}/clarifications"]
    WA3["Charity"] --> WF10(("Read application"))
    WF10 -.-> WN10["Shows the charity application.<br/>Function: GetRecipient<br/>GET /recipients/{id}"]
    WA3["Charity"] --> WF11(("Upload application document"))
    WF11 -.-> WN11["Adds a document to the application.<br/>Function: UploadApplication<br/>POST /recipients/{id}/attachments"]
    WA3["Charity"] --> WF12(("Choose services"))
    WF12 -.-> WN12["Updates selected services.<br/>Function: UpdateCharityServices<br/>PUT /recipients/{id}/services"]
    WA3["Charity"] --> WF13(("Update availability"))
    WF13 -.-> WN13["Records current available quantities.<br/>Function: UpdateCharityDailyCapacity<br/>PUT /recipients/{id}/capacity"]
    WA3["Charity"] --> WF14(("List assigned referrals"))
    WF14 -.-> WN14["Returns permitted assignments.<br/>Function: ListReferrals<br/>GET /referrals"]
    WA3["Charity"] --> WF15(("Draft a report"))
    WF15 -.-> WN15["Creates a report for an assignment.<br/>Function: CreateOutcome<br/>POST /referrals/{id}/outcomes"]
    WA3["Charity"] --> WF16(("Edit a report"))
    WF16 -.-> WN16["Updates an editable report.<br/>Function: UpdateOutcome<br/>PUT /outcomes/{id}"]
    WA3["Charity"] --> WF17(("Attach report evidence"))
    WF17 -.-> WN17["Adds supporting evidence.<br/>Function: UploadEvidence<br/>POST /outcomes/{id}/attachments"]
    WA3["Charity"] --> WF18(("Submit a report"))
    WF18 -.-> WN18["Sends the report for review.<br/>Function: SubmitOutcome<br/>POST /outcomes/{id}/submit"]
    WA4["Coordinator"] --> WF19(("Approve charity application"))
    WF19 -.-> WN19["Records an approval when permitted.<br/>Function: DecideRecipient<br/>POST /recipients/{id}/decisions"]
    WA4["Coordinator"] --> WF20(("Accept a need"))
    WF20 -.-> WN20["Records acceptance of one need.<br/>Function: DecideNeed<br/>POST /requests/{id}/needs/{needId}/decisions"]
    WA4["Coordinator"] --> WF21(("Find eligible charities"))
    WF21 -.-> WN21["Shows matches for the need.<br/>Function: GetEligibleCharities<br/>GET /matching/charities"]
    WA4["Coordinator"] --> WF22(("Assign a need"))
    WF22 -.-> WN22["Records assigned portions.<br/>Function: AllocateNeedReferrals<br/>POST /requests/{id}/needs/{needId}/referrals"]
    WA4["Coordinator"] --> WF23(("Review a report"))
    WF23 -.-> WN23["Records a review decision.<br/>Function: ReviewOutcome<br/>POST /outcomes/{id}/reviews"]
    WA4["Coordinator"] --> WF24(("Complete a request"))
    WF24 -.-> WN24["Completes a request when all required needs are accepted.<br/>Function: CloseRequest<br/>POST /requests/{id}/closure"]
    WA4["Coordinator"] --> WF25(("Create a service category"))
    WF25 -.-> WN25["Adds a category to the catalog.<br/>Function: CreateCategory<br/>POST /catalog/categories"]
    WA4["Coordinator"] --> WF26(("Publish a standard version"))
    WF26 -.-> WN26["Makes a version available for use.<br/>Function: PublishStandardVersion<br/>POST /catalog/standard-versions/{id}/publish"]
    WA4["Coordinator"] --> WF27(("Resolve a requester dispute"))
    WF27 -.-> WN27["Records the coordinator’s dispute resolution.<br/>Function: UpholdRequesterDispute<br/>POST /coordinator/feedback/{id}/uphold"]
    WA5["Administrator"] --> WF28(("Use coordinator review tools"))
    WF28 -.-> WN28["The account role grants access to the same review tools.<br/>Function: GetCurrentUser<br/>GET /auth/me"]
    class WN1,WN2,WN3,WN4,WN5,WN6,WN7,WN8,WN9,WN10,WN11,WN12,WN13,WN14,WN15,WN16,WN17,WN18,WN19,WN20,WN21,WN22,WN23,WN24,WN25,WN26,WN27,WN28 sticky;
    WA4 --> WF30(("Reject charity application"))
    WF30 -.-> WN30["Records a rejection reason.<br/>Function: DecideRecipient<br/>POST /recipients/{id}/decisions"]
    WA4 --> WF31(("Ask for more information"))
    WF31 -.-> WN31["Requests clarification for a need.<br/>Function: DecideNeed<br/>POST /requests/{id}/needs/{needId}/decisions"]
    WA4 --> WF32(("Reject a need"))
    WF32 -.-> WN32["Records rejection of one need.<br/>Function: DecideNeed<br/>POST /requests/{id}/needs/{needId}/decisions"]
    WA4 --> WF33(("Close an unresolved request"))
    WF33 -.-> WN33["Records closure with a reason when allowed.<br/>Function: CloseRequest<br/>POST /requests/{id}/closure"]
    class WN30,WN31,WN32,WN33 sticky;
  end
  classDef sticky fill:#fff2a8,stroke:#a88427,color:#352b12;
```

The website has separate screens for charities and staff. The provider routes also support assigned contributors where authorized. Administrators
inherit coordinator access. The mobile requester uses a separate account
from the beneficiary. Some functions serve more than one screen. A function
name in a note does not grant access to it.

### In what order do the functions run?

The arrows show the server functions used in a typical journey. The yellow
notes explain the steps. Either the mobile app or the website can be used
where the relevant screen exists.

```mermaid
sequenceDiagram
  actor B as Beneficiary
  actor R as Requester
  participant M as Mobile app
  participant W as Website
  participant S as Helping Hands service
  actor C as Coordinator
  actor H as Approved provider
  alt Beneficiary uses mobile
    B->>M: Sign in
    M->>S: Login
    M->>S: GetCurrentUser
    Note right of M: Check the signed-in account
    opt Choose catalog needs
      M->>S: CurrentCatalog
      Note right of M: Show current choices
    end
    B->>M: Confirm authority
    B->>M: Confirm sharing
    alt One described need
      M->>S: CreateSingleNeedRequest
    else Selected needs
      M->>S: CreateRequest
    end
    S-->>M: Saved reference or error
  else Requester uses mobile
    R->>M: Sign in to requester account
    M->>S: Login
    M->>S: GetCurrentUser
    R->>M: Confirm authority
    R->>M: Confirm sharing
    M->>S: CreateThirdPartyIntake
    S-->>M: Saved reference or error
  else Beneficiary uses website
    B->>W: Sign in
    W->>S: Login
    W->>S: GetCurrentUser
    B->>W: Confirm authority
    B->>W: Confirm sharing
    W->>S: CreateRequest
    S-->>W: Saved reference or error
  end
  Note over M,W: Continue only after the service confirms saving
  C->>W: Open a request
  W->>S: GetRequestProgress
  alt More information needed
    W->>S: DecideNeed
    Note right of W: Ask a question about the need
  else Need accepted for referral
    W->>S: DecideNeed
    W->>S: GetEligibleCharities
    W->>S: AllocateNeedReferrals
    Note over C,H: People arrange help outside the system
    H->>W: Draft a report
    W->>S: CreateOutcome
    H->>W: Attach evidence
    W->>S: UploadEvidence
    H->>W: Submit report
    W->>S: SubmitOutcome
    C->>W: Review report
    W->>S: ReviewOutcome
    opt All required needs accepted
      W->>S: CloseRequest
    end
  else Need rejected
    W->>S: DecideNeed
    Note right of W: Record the decision
  end
  alt Beneficiary checks on mobile
    M->>S: ListRequests
    M->>S: GetRequestProgress
    S-->>M: Permitted updates
  else Requester checks on mobile
    M->>S: ListThirdPartyRequests
    M->>S: GetThirdPartyProgress
    S-->>M: Permitted updates
    opt Eligible report
      alt Confirm report
        R->>M: Confirm report
        M->>S: CreateRequesterFeedback
      else Dispute report
        R->>M: Dispute report
        M->>S: CreateRequesterFeedback
      end
    end
  else Beneficiary checks on website
    W->>S: ListRequests
    W->>S: GetRequestProgress
    S-->>W: Permitted updates
  end
```

The sequence shows the main path and selected alternatives. A rejected or
unconfirmed submission must not be shown as saved. Reports and reviews do
not independently prove delivery. The mobile clarification write has a
known security-token limitation in the [technical guide](requirements-and-system-models.md#beneficiary-reads-and-clarification).

### Compact v2

This shorter view shows the main actions. Follow the arrows to see who uses
them. The function names tell the team which service action handles each step.

#### Who does what?

```mermaid
flowchart LR
  subgraph Mobile["Mobile app"]
    B[Beneficiary]
    B --> B1["Create account<br/>RegisterBeneficiary"]
    B --> B2["Sign in<br/>Login"]
    B --> B3["Send one described need<br/>CreateSingleNeedRequest"]
    B --> B4["Browse current choices<br/>CurrentCatalog"]
    B --> B5["Send selected needs<br/>CreateRequest"]
    B --> B6["List own requests<br/>ListRequests"]
    B --> B7["View progress<br/>GetRequestProgress"]
    B --> B8["View history<br/>GetRequestProgress"]
    B --> B9["Answer a clarification<br/>ClarifyNeed / UpdateRequest*"]
    B --> L["Change language<br/>LocaleCubit.select"]
    B --> O["Sign out<br/>Logout"]

    R[Third-party requester]
    R --> R1["Create requester account<br/>RegisterThirdPartyRequester"]
    R --> R2["Sign in<br/>Login"]
    R --> R3["Browse current choices<br/>CurrentCatalog"]
    R --> R5["List own submissions<br/>ListThirdPartyRequests"]
    R --> R6["View submission progress<br/>GetThirdPartyProgress"]
    R --> R7["Add prior-help evidence<br/>UploadPriorHelp"]
    R --> L
    R --> O
  end
  subgraph Web["Website"]
    WB[Beneficiary] --> W1["Send request<br/>CreateRequest"]
    C[Coordinator] --> W2["Review a need<br/>DecideNeed"]
    C --> W3["Assign help<br/>AllocateNeedReferrals"]
    C --> W4["Review a report<br/>ReviewOutcome"]
    H[Approved provider] --> W5["Submit a report<br/>SubmitOutcome"]
    A[Administrator] --> W2
  end
```

The mobile app serves beneficiaries and separate third-party requester
accounts. Staff and provider work stays on the website. The website also
supports beneficiary requests. Users confirm authority and necessary sharing
before sending. Language changes happen on the device. *The clarification
write has a known security-token limitation described in the
[technical guide](requirements-and-system-models.md#beneficiary-reads-and-clarification).

#### What happens to a request?

```mermaid
sequenceDiagram
  actor P as Beneficiary or requester
  participant M as Mobile app
  participant W as Website
  participant S as Helping Hands service
  actor C as Coordinator
  actor H as Approved provider
  alt Beneficiary on mobile
    P->>M: Send own request
    M->>S: CreateRequest
    S-->>M: Request number if saved
    M-->>P: Show confirmation
  else Requester on mobile
    P->>M: Send for another person
    M->>S: CreateThirdPartyIntake
    S-->>M: Request number if saved
    M-->>P: Show confirmation
  else Beneficiary on website
    P->>W: Send own request
    W->>S: CreateRequest
    S-->>W: Request number if saved
    W-->>P: Show confirmation
  end
  Note over M,W: Continue only after saving is confirmed
  C->>W: Review need
  W->>S: DecideNeed
  C->>W: Assign accepted need
  W->>S: AllocateNeedReferrals
  Note over C,H: Assistance is arranged outside the system
  H->>W: Submit report
  W->>S: SubmitOutcome
  C->>W: Review report
  W->>S: ReviewOutcome
  alt Beneficiary checks on mobile
    P->>M: Check progress
    M->>S: GetRequestProgress
    S-->>M: Allowed updates
    M-->>P: Show progress
  else Requester checks on mobile
    P->>M: Check progress
    M->>S: GetThirdPartyProgress
    S-->>M: Allowed updates
    M-->>P: Show progress
  else Beneficiary checks on website
    P->>W: Check progress
    W->>S: GetRequestProgress
    S-->>W: Allowed updates
    W-->>P: Show progress
  end
```

This is the main path. Requests may also need clarification or be rejected.
A report and its review do not independently prove delivery.
