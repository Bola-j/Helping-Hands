# Sprint 2 — Scrum Meeting Summary (Ziad Waleed — `@ZiadWaleed5`)

- **Phase:** Phase 2
- **Author:** Ziad Waleed (`@ZiadWaleed5`)
- **Goal:** Deliver all planned Phase 2 features on top of the Phase 1 architecture and database using feature-first branching, Pull Requests, and passing CI checks.

## Completed Items
- **System Architecture (Phase 1):** Defined the complete platform architecture, workflows, and role-based structure.
- **Database Design & Implementation (Phase 1 & Maintenance):** Designed and implemented the full database schema, relationships, and constraints.
- `[P2-01]` Implemented search & status filtering on the **My request progress** page (`#246`, PR `#250`).
- `[P2-02]` Added inline editable profile details persisted per user email in the **Account** card (`#247`, PR `#252`).
- `[P2-03]` Added header **Notification Center** (`NotificationCenter.jsx`) with unread badge (`9+` cap), mark-as-read, empty state, and `localStorage` persistence (`#248`).
- `[P2-04]` Added drag-and-drop supporting documents/photos uploader (`EvidenceUploader.jsx`) with JPG/PNG/PDF, 5 MB, and 5-file validation (`#249`).

## Blockers & Resolutions
- **Local backend unavailable during UI verification:** Verified production Vite build locally and validated UI components against clean state handling.
- **Branch workflow alignment:** Every feature was developed on a dedicated `phase2/*` branch and merged via Pull Request after CI passed.

## Next Steps
- Complete automated component/unit tests for new Phase 2 UI components.
- Finalize UML documentation, SRS updates, and live deployment verification.
