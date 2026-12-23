# Sprint 2 — Scrum Meeting Summary

- **Phase:** Phase 2 — Feature Expansion & Delivery
- **Scrum Master:** Bola Ghaly (`@Bola-j`)
- **Participants:** Bola Ghaly (`@Bola-j`), Ziad Waleed (`@ZiadWaleed5`), Ali Fathy (`@alifathyy`), Hussien Okely (`@HussienOkely`)
- **Sprint Goal:** Deliver Phase 2 user-facing features, finalize Agile/SRS/README documentation, and maintain passing CI/CD pipelines with live deployment.
- **Repository status (2026-12-22):** All 110 tracked issues are closed (108 completed, 2 closed `NOT_PLANNED`: `#143`, `#144`), with 155 merged PRs and 0 open issues or PRs.

## Completed Items by Member
- **Ziad Waleed (`@ZiadWaleed5`):**
  - `[P2-01]` Search and status filtering in **My request progress** (`#246`/PR `#250`).
  - `[P2-02]` Editable profile details in the **Account** card (`#247`/PR `#252`).
  - `[P2-03]` Header **Notification Center** (`NotificationCenter.jsx`) with unread badge, mark-as-read, empty state, and `localStorage` persistence (`#248`/PR `#253`), plus per-user isolation fix (PR `#272`).
  - `[P2-04]` Drag-and-drop supporting documents/photos uploader (`EvidenceUploader.jsx`) with JPG/PNG/PDF, 5 MB, and 5-file validation (`#249`/PR `#254`).
  - Documentation & clarity updates: system models/diagrams v1.6 (PR `#274`) and clearer transaction/conflict messages (PR `#275`).
- **Bola Ghaly (`@Bola-j`):**
  - Third-party requester backend workflow (`#217`/PR `#222`).
  - Coordinator assignment charity contact data and follow-up UI (`#267`, `#269`, `#270`/PR `#268`).
  - Role welcome emails & Gmail SMTP local override (`#229`/PR `#231`, PR `#251`), and complete signup password requirements (`#255`/PR `#256`).
  - Azure hosting plan (`#49`/PR `#233`), automated pre-deployment backups (`#239`/PR `#240`, PR `#241`), release automation and rollback rehearsal (`#51`/PR `#238`, PR `#262`), and closure reconciliation (`#227`, `#228`).
- **Ali Fathy (`@alifathyy`):**
  - Responsive layouts (`#141`/PR `#208`), web redesign proposal (`#209`/PR `#213`), role-based web surfaces (`#210`/PR `#230`, PR `#237`), and third-party requester web journey (`#218`/PR `#232`).
  - Registration password guidance & confirmation (`#242`/PR `#244`), requester redirect fix (`#243`/PR `#245`), live web deployment check (`#62`/PR `#264`), and request progress layout restoration (PR `#271`).
- **Hussien Okely (`@HussienOkely`):**
  - Third-party requester Flutter flows (`#142`/PR `#223`), multi-need intake and progress (`#146`, `#147`), accessibility/Arabic RTL review (`#158`), requirements/model tracing (`#159`), and approved brand identity (`#211`).

## Blockers & Resolutions
- **Local backend unavailable during UI verification:** Verified production Vite build locally and validated UI components against clean state handling.
- **Branch protection & CI enforcement:** Every feature and documentation update was developed on a dedicated branch and merged via Pull Request after passing CI checks.
- **Three-host release boundary (`#228`):** Closed with repository owner approval citing linked single-host Azure verification, API migration/rollback rehearsal, and web CI evidence (`#261`, `#262`, `#264`). Separate three-host DNS/TLS and the complete deployed browser/security matrix are not established by those links.

## Next Steps
- Record final instructor/review meeting dates, attendance, and retrospective actions.
- Keep live three-host DNS/TLS, physical mobile device checks, and external mail delivery separate from closed backlog issues.
