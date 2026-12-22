# Sprint 2 — Scrum Meeting Summary (Ziad Waleed — `@ZiadWaleed5`)

- **Phase:** Phase 2
- **Author:** Ziad Waleed (`@ZiadWaleed5`)
- **Goal:** Deliver all planned Phase 2 features on top of the Phase 1 architecture and database using feature-first branching, Pull Requests, and passing CI checks.

## Completed Items
- **System Architecture & Database (Phase 1 & Maintenance):** Defined the complete platform architecture, workflows, role-based structure, and full database schema, relationships, and constraints.
- `[P2-01]` Implemented search & status filtering on the **My request progress** page (`#246`/PR `#250`).
- `[P2-02]` Added inline editable profile details persisted per user email in the **Account** card (`#247`/PR `#252`).
- `[P2-03]` Added header **Notification Center** (`NotificationCenter.jsx`) with unread badge (`9+` cap), mark-as-read, empty state, and `localStorage` persistence (`#248`/PR `#253`), and isolated notifications per user while removing default login alerts (PR `#272`).
- `[P2-04]` Added drag-and-drop supporting documents/photos uploader (`EvidenceUploader.jsx`) with JPG/PNG/PDF, 5 MB, and 5-file validation (`#249`/PR `#254`).
- **Documentation & Clarity:** Added Sprint 1 & 2 Agile tracking docs (PR `#257`, PR `#258`), updated README/SRS to v1.6 (PR `#260`), updated system models with UML class diagram and Phase 2 architecture (PR `#274`), and improved clarity in transaction and conflict messages (PR `#275`).

## Blockers & Resolutions
- **Local backend unavailable during UI verification:** Verified production Vite build locally and validated UI components against clean state handling.
- **Branch workflow alignment:** Every feature was developed on a dedicated `phase2/*` or `fix/*` branch and merged via Pull Request after CI passed.

## Next Steps
- Record team review feedback, meeting dates, and retrospective actions.
- Coordinate any follow-up automated component/unit tests for Phase 2 UI components as needed.
