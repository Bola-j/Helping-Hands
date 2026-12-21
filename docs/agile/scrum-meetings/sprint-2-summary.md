# Sprint 2 — Scrum Meeting Summary

- **Phase:** Phase 2 — Feature Expansion & Delivery
- **Scrum Master:** Bola Ghaly
- **Participants:** Bola Ghaly, Ziad Waleed (`@ZiadWaleed5`), Ali Fathy, Hussien Okely
- **Sprint Goal:** Deliver Phase 2 user-facing features, finalize Agile/SRS/README documentation, and maintain passing CI/CD pipelines with live deployment.

## Completed Items by Member
- **Ziad Waleed (`@ZiadWaleed5`):**
  - `[P2-01]` Search and status filtering in **My request progress** (`#246` / PR `#250`).
  - `[P2-02]` Editable profile details in the **Account** card (`#247` / PR `#252`).
  - `[P2-03]` Header **Notification Center** (`NotificationCenter.jsx`) with unread badge, mark-as-read, empty state, and `localStorage` persistence (`#248`).
  - `[P2-04]` Drag-and-drop supporting documents/photos uploader (`EvidenceUploader.jsx`) with JPG/PNG/PDF, 5 MB, and 5-file validation (`#249`).
- **Bola Ghaly:** Configured Gmail SMTP local override (PR `#251`), maintained protected `main` branch CI gates, and supported Azure live deployment.
- **Ali Fathy:** Continued React web UI refinements and browser workflow checks.
- **Hussien Okely:** Continued Flutter mobile alignment and verification.

## Blockers & Resolutions
- **Local backend unavailable during UI verification:** Verified production Vite build locally and validated UI components against clean state handling.
- **Branch protection & CI enforcement:** Every feature and documentation update was developed on a dedicated branch and merged via Pull Request after passing CI checks.

## Next Steps
- Complete final end-to-end verification on the live Azure deployment before the discussion slot.
- Link `docs/agile/` inside `README.md` under **Project documents**.
