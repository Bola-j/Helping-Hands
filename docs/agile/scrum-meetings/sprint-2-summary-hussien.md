# Sprint 2 summary — Hussien Okely

## Goal and scope

The second mobile increment expands the beneficiary journey and adds a separate third-party requester journey. It also improves accessibility, aligns the visual identity and records regression and release evidence.

This summary groups the Phase 2 mobile work under Sprint 2 for review. Exact sprint dates and the team's accepted sprint backlog need confirmation from the shared meeting or board records.

## Work completed

### Brand identity

The Flutter theme, reusable components and platform launch assets were aligned with the approved Helping Hands identity. The app uses the approved colors, fonts and mark across its mobile surfaces.

**Evidence** — [Brand implementation #211](https://github.com/Bola-j/Helping-Hands/issues/211) ([commit 103eb59](https://github.com/Bola-j/Helping-Hands/commit/103eb59)), [asset attribution](../../../mobile/docs/brand-asset-attribution.md) and [verification](../../../mobile/docs/issue-211-verification.md).

### Multi-need requests

A beneficiary can choose current catalog standards, enter quantities, edit or remove needs, review the request and confirm authority and information sharing. The API checks the selected versions again before creating the request.

If a standard has changed, the app asks the person to refresh and replace the stale selection. An uncertain submission is shown as unconfirmed and the person is directed to check My Requests.

**Evidence** — [Implementation](https://github.com/Bola-j/Helping-Hands/commit/0fd7c38) and [contract and screen mapping](../../../mobile/docs/multi-need-issue-146.md).

### Request details and history

A beneficiary can open an authorized request to see the returned status, needs, quantities and available history. Where the API permits clarification, the app uses the supported update and version fields.

The display distinguishes a participant's report from a coordinator's review. Neither is presented as independent proof of delivery. Unrelated records and private evidence are not shown.

**Evidence** — [Implementation](https://github.com/Bola-j/Helping-Hands/commit/1147464) and [contract mapping](../../../mobile/docs/issue-147-contract-and-screen-mapping.md).

### Third-party requesting

A requester has separate registration and sign-in entry points, submits for another fictional person with the required confirmations, and follows their own submissions. The shared API enforces the requester role and ownership.

The requester screens use the existing mobile identity. The inspected beneficiary Figma exports did not contain dedicated requester frames, so the requester layout was adapted from the established components and API contract.

**Evidence** — [Implementation #142](https://github.com/Bola-j/Helping-Hands/issues/142) ([PR #223](https://github.com/Bola-j/Helping-Hands/pull/223), [commit 2ad57f2](https://github.com/Bola-j/Helping-Hands/commit/2ad57f2)), [API password-policy alignment](https://github.com/Bola-j/Helping-Hands/commit/d5e457c) and [contract review](../../../mobile/docs/issue-142-contract-and-design-review.md).

### Accessibility and Arabic

The review improved directional alignment, text scaling, touch targets, semantics and contrast. Latin identifiers and credentials retain their reading direction while Arabic content follows the right-to-left layout.

The recorded visual review covered Welcome, Create Account and Sign In on iOS and Welcome on Android. VoiceOver, TalkBack, keyboard and switch navigation remain unverified manually.

**Evidence** — [Accessibility review](../../mobile-issue-158-accessibility-review.md).

### Regression and system handoff

The Flutter workflow runs formatting, analysis, tests and Android builds, plus an unsigned iOS build on macOS. The release guide records build outputs and explains safe configuration and signing requirements. Mobile models trace requirements to screens, API routes and tests.

**Evidence** — [CI implementation](https://github.com/Bola-j/Helping-Hands/commit/d423123), [passing CI run 80](https://github.com/Bola-j/Helping-Hands/actions/runs/49782666511), [release guide](../../../mobile/docs/phase-2-release-guide.md) and [requirements and models #159](https://github.com/Bola-j/Helping-Hands/issues/159) ([doc](../../../mobile/docs/requirements-and-system-models.md)).

## Verification and acceptance evidence

The [release guide](../../../mobile/docs/phase-2-release-guide.md) records 138 passing unit/widget tests, successful Android debug and unsigned iOS builds, and native API smoke runs on Android API 36 and iOS 18.6. The smoke runs used a disposable API and fictional accounts. They checked beneficiary and requester registration, sign-in, submission, progress/history and sign-out.

The recorded CI run covers commit `d423123`. The unsigned iOS build and Android debug build are not signed distribution releases. The workflow did not retain downloadable artifacts. Physical devices and a complete manual assistive-technology walkthrough remain unverified.

## Challenges and decisions

- **Contract limits** — Use only returned fields and authorized projections. Some history details are hidden from beneficiaries, and the API does not provide a general reopen operation for unresolved quantities.
- **Submission recovery** — Preserve input after recoverable errors. Do not automatically repeat an uncertain write.
- **Requester privacy** — The API checks the submitting account and role. The requester flow must not expose unrelated beneficiary records.
- **Release decisions** — Signing, distribution and whether a beta channel meets the course requirement need the release owner's decision. See the release guide for the recorded status.

## Review and retrospective

Suggested review demonstration

1. Submit a multi-need request with current standards and inspect its confirmed reference and progress.
2. Sign out, enter the requester flow and show the requester's own submission.
3. Explain validation, expired sessions, denied access, conflicts and uncertain outcomes using the focused tests.
4. Show the CI run, build evidence, system models and known platform limitations.

Actual reviewer feedback and retrospective decisions have not been supplied here. Record them after the team review.
