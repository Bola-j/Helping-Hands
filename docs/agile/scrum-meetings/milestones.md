# Project Milestones — Helping Hands

**Team:**
- **Bola Ghaly (`@Bola-j`)** — Backend Development & Scrum Master
- **Ziad Waleed (`@ZiadWaleed5`)** — Database & Architecture Design
- **Ali Fathy (`@alifathyy`)** — React Web Application UI & Browser Workflows
- **Hussien Okely (`@HussienOkely`)** — Cross-Platform Mobile App Development (Flutter)

**Repository status (2026-12-22):** 110/110 issues closed (108 completed, 2 closed `NOT_PLANNED` for out-of-scope charity workflows on Flutter: `#143`, `#144`), 155 merged PRs, 0 open issues or PRs. All 110 issues have assigned owners.

---

## Phase 1 — Core Foundation & MVP
- **Status:** Completed
- **Key Deliverables:**
  - **System Architecture & Database (Ziad Waleed):** Platform architecture, multi-role workflows, governance alignment (Egyptian Law No. 149 of 2019), and PostgreSQL relational schema/constraints (`#24`/PR `#102` reminder scheduling state).
  - **Backend API & Infrastructure (Bola Ghaly):** `.NET 10` API, authentication & antiforgery security, PostgreSQL & S3-compatible SeaweedFS storage setup, Mailpit SMTP integration, API CI pipeline, and Playwright CI fix (`#201`/PR `#202`).
  - **Web Application (Ali Fathy):** React + Vite web client (`#138`/PR `#163`, `#168`), session management, signup/login checks (`#11`/PR `#180`), core routes (`/demo`, `/requests/new`, `/charity/services`, `/coordinator/*`), and Playwright browser tests (`PR #190`).
  - **Mobile Application (Hussien Okely):** Beneficiary-only Flutter app covering native cookie sessions (`#139`/PR `#167`), account access, single-need request submission, and personal request list (`#151`–`#157`).

---

## Phase 2 — Feature Expansion, Documentation & Delivery
- **Status:** Completed (all tracked issues closed and merged via Pull Requests to `main`)
- **Key Deliverables:**
  - **Bola Ghaly (`@Bola-j`):**
    - Third-party requester API workflow (`#217`/PR `#222`)
    - Coordinator assignment charity contact data and UI wiring (`#267`, `#269`, `#270`/PR `#268`)
    - Role welcome email & Gmail SMTP local override (`#229`/PR `#231`, PR `#251`) and signup password guidance (`#255`/PR `#256`)
    - Azure hosting plan, pre-deployment backups, release automation and rollback verification (`#49`/PR `#233`, `#51`/PR `#238`, `#239`/PR `#240`, PR `#241`, PR `#262`, `#227`, `#228`)
  - **Ziad Waleed (`@ZiadWaleed5`):**
    - `[P2-01]` Search and status filtering in **My request progress** (`#246`/PR `#250`)
    - `[P2-02]` Editable profile details in **Account** card (`#247`/PR `#252`)
    - `[P2-03]` In-app **Notification Center** in header (`#248`/PR `#253`) and per-user isolation fix (PR `#272`)
    - `[P2-04]` Supporting documents and photo upload in **Request support** form (`#249`/PR `#254`)
    - System models/diagrams v1.6 (PR `#274`) and clearer transaction/conflict messages (PR `#275`)
  - **Ali Fathy (`@alifathyy`):**
    - Responsive workflow layouts (`#141`/PR `#208`) and web CI automation (`#61`)
    - Web redesign proposal & role-specific surfaces (`#209`/PR `#213`, `#210`/PR `#230`, PR `#237`)
    - Third-party requester web workflow (`#218`/PR `#232`)
    - Registration password guidance & confirmation (`#242`/PR `#244`), requester redirect fix (`#243`/PR `#245`), live web deployment verification (`#62`/PR `#264`), and request progress layout restoration (PR `#271`)
  - **Hussien Okely (`@HussienOkely`):**
    - `[P2-MOB-01]` Third-party requester Flutter flows (`#142`/PR `#223`)
    - Multi-need intake & progress (`#146`, `#147`)
    - Accessibility/Arabic RTL review (`#158`), requirements/model tracing (`#159`), and approved brand identity (`#211`)

---

## Live Deployment & Verification Boundaries
- **Production Demo:** [https://hh-live.belgiumcentral.cloudapp.azure.com/](https://hh-live.belgiumcentral.cloudapp.azure.com/)
- **Boundary note:** Issue `#228` was closed with repository owner approval citing linked single-host Azure verification, API migration/rollback rehearsal, and web CI evidence (`#261`, `#262`, `#264`). Separate three-host DNS/TLS and the full deployed browser/security matrix are not established by those links.
