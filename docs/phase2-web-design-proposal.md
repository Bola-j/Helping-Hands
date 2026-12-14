# Phase 2 React website design proposal

**Ticket:** #209 · **Status:** approved by the product owner on 15 December 2026 for Phase 2 design entry; implementation remains in #210 and #218
**Scope:** design and information architecture only. This document does not claim that the proposed redesign has been implemented.

Review the companion [responsive design board](phase2-web-design-board.html) in a browser. It provides role-host concepts, key workflow screen compositions, reusable states and responsive layout examples. The board is a static design artifact, not part of the React application.

## 1. Current product and web baseline

The current React site is a single-host JavaScript browser application. Public routes include `/`, `/how-it-works`, `/login`, `/register/beneficiary` and `/register/charity`. Authenticated role workspaces include beneficiary request submission and progress; charity application, service/capacity and assigned referrals; and coordinator request review, matching/referral, follow-up/closure, service standards and charity-application review. The website is not a PWA. Phase 2 plans separate third-party requester journeys in Flutter #142 and web #218, backed by API #217; these are proposed work, not current routes.

The signed-in navigation currently derives links from the session roles. Both `Coordinator` and `Administrator` receive coordinator links because administrators inherit coordinator permissions. Existing account and registration behavior is material to the design: beneficiary and charity registration do not create an authenticated session, the beneficiary must sign in separately to submit a request, and a charity applicant waits for coordinator approval before it can act as an active charity representative.

This proposal retains those observable workflow and API/session contracts. Host routing, cookie domain, shared sign-in between subdomains and behavior for accounts with multiple roles need technical and product confirmation before implementation.

## 2. Proposed host-to-role map

Use placeholders until a production registrable domain is selected. Examples below use `example.test` only as a design placeholder; it is not a domain recommendation.

| Host | Intended audience | Allowed roles | Main entry paths | Wrong-host behavior |
| --- | --- | --- | --- | --- |
| `requester.<domain>` | Beneficiaries and third-party requesters | `Beneficiary`; proposed separate third-party requester identity from API #217 | Requester landing, separate registration/sign-in paths, own request intake and progress, approved completion and optional confirmation/dispute | Explain that this host is for requester tasks. Offer a link to the correct host only when the server-confirmed session authorizes a destination; otherwise offer sign-out and sign-in on this host. |
| `charity.<domain>` | Charity applicant and representative | `RecipientRepresentative` | Charity landing, representative sign-in, charity application signup, application status, services/capacity, assigned referrals and reports | Show a clear role mismatch and a safe way to switch host. Pending/rejected applicants see their application state and permitted actions, never active referral tools. |
| `admin.<domain>` | Coordinators and platform administrators | `Coordinator`, `Administrator` | Coordinator sign-in, assistance-request review, matching, follow-up/closure, standards and charity application review | Show a denied-role page; do not load workspace data or silently translate roles. Provide a sign-out or return-to-correct-host action. |

**Third-party requester boundary:** This design covers the proposed web journey in #218 as well as the current beneficiary journey. #209 provides design approval, #210 implements the shared redesign and host integration, #217 owns identity and API authorization, and #218 delivers the requester web workflow. The host never grants access by itself. API #217 must restrict views to the account's submitted requests and evidence explicitly cleared for requester viewing.

**Multiple roles:** Proposed default is to keep each host’s workspace scoped to its allowed roles and present a “Switch workspace” choice only for a session whose server-confirmed roles authorize more than one host. No host should infer authorization solely from a route, cached role, email address or client-side display state. Product approval is required for whether a cross-host workspace switch is desired.

## 3. Journey maps

### Beneficiary/requester host

```mermaid
flowchart LR
  A[requester.<domain> landing] --> B{Existing account?}
  B -- No --> C[Beneficiary signup]
  C --> D[Account created + reference]
  D --> E[Sign in separately]
  B -- Yes --> E
  E --> F{Session and role allowed?}
  F -- No --> G[Role mismatch / denied guidance]
  F -- Yes --> H[Requester home]
  H --> I[Request support]
  I --> J{Input valid?}
  J -- No --> K[Inline validation + focus first error]
  J -- Yes --> L[Submitted reference]
  L --> M[My request progress]
  M --> N[Clarification response, status and history]
```

Landing → sign-in/signup → welcome/workspace → request support → confirmation → request progress. Show a signed-in user’s own requests and no other requester’s records. Empty progress introduces how submitted requests will appear. During catalog/profile load, preserve an announced loading state. A service outage leaves the form unsubmitted and gives a retry path; a stale standard conflict asks the user to refresh choices and review before retrying.

The proposed third-party path on this host has a distinct registration and sign-in choice. It asks for only necessary details about a new beneficiary or case, a description of prior help with optional quantity/date/evidence, and required authority and sharing confirmations. After submission, it shows a receipt and an own-submission list/detail with progress and history. A coordinator reviews duplicates and alone links an existing profile. On completion, the requester sees the approved helping organization, reported help, coordinator decision and only evidence expressly cleared for requester viewing. Confirmation is optional; a dispute leaves the affected need unresolved until coordinator follow-up, and closure remains the coordinator's decision. Prior-help claims never reduce remaining need automatically. The interface must distinguish validation, loading, expired/denied access, conflict, unavailable service and uncertain submission. These screens depend on API #217 and are delivered in web #218, not by the design ticket.

### Charity host

```mermaid
flowchart LR
  A[charity.<domain> landing] --> B{Existing account?}
  B -- No --> C[Representative and organization signup]
  C --> D[Application received / pending]
  D --> E[Sign in separately]
  B -- Yes --> E
  E --> F{Active representative?}
  F -- No --> G[Application status and allowed documents]
  F -- Yes --> H[Charity home]
  H --> I[Services and daily capacity]
  H --> J[Assigned referrals]
  J --> K[Report outcome]
  K --> L[Upload private evidence]
  L --> M[Submit report to coordinator]
```

Keep application review status visible and distinguish pending, approved and rejected. Pending/rejected users can review permitted application information and follow coordinator guidance; they cannot see service/capacity or referral tools. Active representatives select an organization only if membership allows more than one. Empty capacity, no assigned referrals, file validation, unavailable upload, expired session and stale update states remain explicit. Evidence actions identify accepted file types/size and what happens after upload; private attachments are never previewed as public content.

### Coordinator/administrator host

```mermaid
flowchart LR
  A[admin.<domain> landing] --> B[Sign in]
  B --> C{Coordinator or Administrator?}
  C -- No --> D[Denied role guidance]
  C -- Yes --> E[Admin workspace]
  E --> F[Review request + decide each need]
  F --> G[Match accepted need to eligible charity]
  G --> H[Allocate all or part]
  H --> I[Review charity outcome and private evidence]
  I --> J{Required needs accepted and fulfilled?}
  J -- No --> K[Show blockers; keep open]
  J -- Yes --> L[Confirm closure]
  L --> M[Closed with request history]
  E --> N[Review charity application]
  E --> O[Manage standards and history]
```

Use a persistent primary workspace navigation with active section, page title, queue/list context and a clear detail region. On narrow screens, show the list first and selected detail next; provide a visible way back to the list. Critical decisions show the impact, required reason and current record version. A conflict refreshes the record and explains that the decision was not applied; do not retry a stale decision silently. Closure confirmation names the request and summarizes completion; blockers remain visible when closure is unavailable.

## 4. Key screen and interaction specifications

| Experience | Screens and primary contents | Important states and interactions |
| --- | --- | --- |
| All public hosts | Role-specific landing, concise purpose, one primary sign-in action and signup action only where allowed; clear “wrong workspace?” host links | Host unavailable/configuration error; keyboard-visible focus; no role claim inferred from host alone |
| Requester | Separate beneficiary and third-party registration/sign-in, registration receipt, request form with multiple need cards, third-party new case and prior-help entry, submission receipt, own-request list/detail/progress/history, cleared completion summary, optional confirmation/dispute and clarification response | Field errors beside labels; focus/announce first error; loading catalog/profile; no published services; 401/403; 409 stale standard or conflicting update; unavailable service; uncertain submission; empty requests; submitted reference and history; restricted evidence remains hidden |
| Charity | Sign-in, representative signup, application received/status, supporting-document upload, supported services and daily capacity, assigned referral detail, report form/evidence and report status | Pending/rejected/approved; no membership; empty services/referrals; invalid/oversize file; uploading/saved/submitted; private evidence; expired session; stale capacity/report conflict; API unavailable |
| Admin | Sign-in, request queue/review and need decisions, matching queue/candidates/allocation, outcome/evidence review, closure readiness/history, charity application review, standards/version/history | Empty queues; loading; denied role; required rejection/clarification reason; partial fulfillment blockers; stale version conflict; evidence unavailable/forbidden; API unavailable; confirm before closure |

### Navigation and shared patterns

- Keep the host’s main navigation visible while moving between its services. Use descriptive text labels, one persistent active-state treatment and an Account menu with the current user, allowed workspace-switch links and Sign out.
- Landing pages explain who the host serves and offer a clear route to sign in or register. Auth pages show the host identity so a user can recognize an accidental host mismatch.
- Use one page heading, short lead, predictable main column, restrained secondary navigation, and consistent cards, forms, tables/lists, status chips and notices.
- Keep form labels visible; help text is connected to fields; errors are text, not color alone. Use inline correction for field issues and a page-level alert for service/permission/conflict issues.
- For destructive/high-impact actions, use a semantic confirmation dialog with a heading, explanation, cancel as the safe default, clear confirm label, keyboard focus containment/restoration and Escape behavior. If a dialog cannot be implemented accessibly, use a page-level confirmation step instead.
- Status text always accompanies color. Loading uses a concise status announcement; empty states explain why there is no data and the next available action; unavailable states preserve safe user-entered data when possible without claiming a write succeeded.

## 5. Responsive and accessibility direction

The prototype supports review at 390 × 844 phone, 768 × 1024 tablet and 1440 × 900 desktop frames; these are proposed representative viewports, not device certification or completed browser evidence. The existing #141 checks use 320 × 740, 375 × 812, 768 × 1024 and 1280 × 800; the final implementation should retain those and add the agreed design-review sizes only if the team accepts them.

| Layout concern | Phone | Tablet | Desktop |
| --- | --- | --- | --- |
| Navigation | Compact host bar; labeled menu or wrapped links with active section and sign-out reachable; no hover-only control | Persistent compact navigation; allow two rows when needed | Persistent full workspace nav and active section |
| Queue/detail pages | Queue selection then detail; avoid squeezed side-by-side columns | Stacked or narrow queue rail depending available width; preserve readable detail | Queue/list rail plus flexible detail panel |
| Forms | One column, full-width controls, grouped repeated needs, sticky actions only if they never cover content | One column or balanced two-column groups where reading order stays clear | Form and contextual help can share space without narrowing controls |
| Tables and status | Convert rows to labeled cards; keep all actions available | Use compact table only when columns remain legible | Data table with clear headings and responsive overflow strategy |
| Dialogs | Near-full-screen sheet with visible close/cancel and safe scrolling | Centered bounded dialog | Centered bounded dialog |

Target WCAG 2.2 AA as a design goal, subject to implementation validation: semantic landmarks/headings, keyboard-only completion, visible focus, logical focus order, sufficient contrast, 44 CSS px touch targets where practical, zoom/reflow without ordinary-content horizontal scroll, reduced-motion respect, and screen-reader status/alert announcements. Arabic and RTL need a language decision and a separate accessibility review; do not claim an Arabic layout from this English-only proposal.

## 6. Visual language proposal

The static board uses a restrained, high-contrast community-service direction: warm off-white canvas, white work surfaces, deep blue-green text, teal action color, quiet borders, rounded but not pill-heavy surfaces, and a system sans stack. This direction follows the current website’s observed tokens in `web/src/ui-system.css`; it is **provisional** pending review of the brand kit and approval of the proposed identity. Do not treat the visual board’s colors or typography as approved brand values.

Reusable components: host header; workspace navigation; page intro; queue/list item; record summary; status chip; field with hint/error; repeated need card; evidence row; progress summary; empty/loading/error panel; confirmation surface; responsive action row. Shared vocabulary should use “requester” for the host/experience and “beneficiary” only for the person receiving assistance. Coordinator/admin terminology follows the existing authorization model.

## 7. API, host and session assumptions

1. Continue using the existing same-origin `/api/v1` browser contract and proxy model per host. This design changes no endpoint, method, payload, response, role, cookie or antiforgery behavior. The proposed third-party workflow needs the separate reviewed API contract in #217 before web #218 can deliver it.
2. Today’s local system uses `localhost` and does not prove production subdomain routing. Production domain, DNS/TLS, deployment, per-host proxy configuration and safe return URLs are open.
3. The API uses secure session and antiforgery cookies. Cross-subdomain cookie scope, CSRF origin validation, session continuity, logout behavior and sign-in redirection must be reviewed by the API/security owner before multi-host rollout. Do not broaden cookie domain or weaken SameSite as a design implementation shortcut.
4. Host mismatch UI is guidance only. API authorization remains the enforcement point. Do not reveal protected record existence or switch to a role based only on browser cache.
5. Registration remains separate from login. Beneficiary success routes to sign-in and then requester home; charity success routes to pending application guidance/sign-in, then only to application status while inactive.

## 8. Decisions and open questions

### Proposed design decisions for review

- Use three role-specific host experiences, with the domain itself still a placeholder.
- Map Administrator and Coordinator to the admin host; Charity applicants and active representatives to charity; Beneficiaries to requester.
- Keep current API/session behavior for existing flows; use the separate API #217 contract for the proposed third-party requester journeys in Flutter #142 and web #218.
- Make role mismatch explicit and non-destructive; never infer authorization from host alone.
- Use the visual direction in the board only as provisional until the supplied brand assets are published and accepted.

### Open questions for product owner/team

1. What registrable domain and canonical host names should be used? Is a separate admin subdomain appropriate for the project?
2. Should a person with more than one allowed role switch workspace without re-authentication, and what host should be the default after sign-in?
3. What actions and screens are unique to Platform Administrator beyond inherited coordinator permissions? Current requirements describe inherited coordinator access, not a separate admin console.
4. Which intake, progress, cleared-evidence and confirmation/dispute screens in web #218 need additional design review after API #217 contracts are settled?
5. Which brand-kit palette, logo/marks, typography, voice and Arabic/RTL decisions are approved? The [tracked brand kit](references/helping-hands-brand-kit/README.md) is available for review; its presence does not itself record approval.
6. Which additional team reviewers will assess the approved direction during implementation, and what deviations need a follow-up decision?
7. Who owns the capacity and sequencing for implementation #210 and requester web #218, including dependencies on API #217 and web CI/deployment?

## 9. Review and approval record

| Review record | Status |
| --- | --- |
| Design proposal and static board prepared | Ready for review; this is not implementation |
| Product owner/team review | Product owner approved the revised proposal and board in this planning conversation on 15 December 2026 |
| Host-to-role map approved | Approved for the three proposed entry points; production domain and security configuration remain in #49 |
| Proposed visual identity approved | Pending explicit decision; referenced brand kit is tracked in the repository |
| Phase 2 entry gate | **Approved for design entry** by the product owner on 15 December 2026; this does not claim implementation or deployment |
| Implementation issues | #210 tracks shared web implementation; #218 tracks the separate requester web journey, blocked by API #217 |

### Feedback log

On 15 December 2026, the product owner approved the revised proposal and board after the third-party requester web journey was added and the three-host map was presented. No separate team feedback, production domain decision, cookie/CSRF design approval, or final brand-identity approval was supplied. Keep those decisions open under #49, #210, #211 and #218 as applicable.

## 10. Implementation handoff after approval

Refine #210 and #218 after approval. They should include the accepted host map and domain decision, selected identity assets/tokens, approved role-switch and wrong-host rules, production proxy/cookie/CSRF design review, route migration plan, responsive/accessibility acceptance, browser and failure-state evidence matrix, and rollout/deployment dependencies. #218 depends on API #217. The implementation must preserve existing API contracts unless an independently reviewed change is explicitly approved.
