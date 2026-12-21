# Project Milestones — Helping Hands

**Team:**
- **Bola Ghaly** — Backend Development & Scrum Master
- **Ziad Waleed (`@ZiadWaleed5`)** — Database & Architecture Design
- **Ali Fathy** — React Web Application UI & Browser Workflows
- **Hussien Okely** — Cross-Platform Mobile App Development (Flutter)

---

## Phase 1 — Core Foundation & MVP
- **Status:** Completed
- **Key Deliverables:**
  - **System Architecture & Database (Ziad Waleed):** Platform architecture, multi-role workflows, governance alignment (Egyptian Law No. 149 of 2019), and PostgreSQL relational schema/constraints.
  - **Backend API & Infrastructure (Bola Ghaly):** `.NET 10` API, authentication & antiforgery security, PostgreSQL & S3-compatible SeaweedFS storage setup, Mailpit/Gmail SMTP integration, and initial CI pipeline.
  - **Web Application (Ali Fathy):** React + Vite web client, session management, core routes (`/demo`, `/requests/new`, `/charity/services`, `/coordinator/*`), and Playwright browser tests.
  - **Mobile Application (Hussien Okely):** Beneficiary-only Flutter app covering account access, single-need request submission, and personal request list.

---

## Phase 2 — Feature Expansion, Documentation & Delivery
- **Status:** Completed / In Final Review (merged via Pull Requests to `main`)
- **Key Deliverables:**
  - **Ziad Waleed (`@ZiadWaleed5`):**
    - `[P2-01]` Search and status filtering in **My request progress** (`#246` / PR `#250`)
    - `[P2-02]` Editable profile details in **Account** card (`#247` / PR `#252`)
    - `[P2-03]` In-app **Notification Center** in header (`#248`)
    - `[P2-04]` Supporting documents and photo upload in **Request support** form (`#249`)
  - **Bola Ghaly (Scrum Master & Backend):**
    - Gmail SMTP local override & deployment environment configuration (PR `#251`)
    - GitHub Actions CI/CD maintenance, API/integration test gates, and live Azure deployment
  - **Ali Fathy (Web UI & Workflows):**
    - Frontend integration, browser workflow verification, and UI consistency across roles
  - **Hussien Okely (Mobile — Flutter):**
    - Mobile client maintenance and alignment with backend API contracts

---

## Live Deployment
- **Production Demo:** [https://hh-live.belgiumcentral.cloudapp.azure.com/](https://hh-live.belgiumcentral.cloudapp.azure.com/)
