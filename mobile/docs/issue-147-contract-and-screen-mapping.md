# Issue #147: Request details and history contract mapping

This note records the contracts used by the beneficiary request details and
history screens. It is based on the API route handlers and response projections
in the repository, not on the broader planned API roadmap.

## Figma mapping

The design references are the exported Phase 2 frames `12 · Request Details &
Progress` and `13 · Request History` in the supplied Figma export folder. The
details frame shows the request reference and status, an overall summary,
per-need requested/assigned/accepted/remaining quantities, clarification
information, a history action, and the existing beneficiary navigation. The
history frame is a chronological record with a notice distinguishing an update
from proof that assistance was delivered. The implementation follows those
structures and the app's existing cards, status badges, typography, colors, and
navigation. It does not add a separate Phase 2 flow beyond the requested detail
and history views.

## API routes and fields used

| Route | Beneficiary projection used | Notes |
| --- | --- | --- |
| `GET /api/v1/requests/{id}/progress` | Request `id`, `reference`, `status`, `description`, `needs`, `history`; need standard/service, quantities and status; assignments and participant report/outcome fields | The handler uses `VisibleRequests`; requests outside the signed-in beneficiary's visibility return 404. Evidence is included only for staff. |
| `GET /api/v1/requests/{id}` | Request `id`, `reference`, `isMultiNeed`, `version`, description/status, and recorded need projection | Used to determine which supported clarification write and version token apply. Its ID is checked against the requested ID. |
| `GET /api/v1/requests/{requestId}/needs/{needId}/history` | `action`, `reason`, category/service labels, `occurredAt` | Queried only for a need currently in `Clarification`, to show the current request for information. The handler verifies beneficiary ownership. |
| `PUT /api/v1/requests/{id}` | Input `{ description, version }` | Existing legacy single-need clarification response. Only an owner's request awaiting clarification can be updated. |
| `POST /api/v1/requests/{requestId}/needs/{needId}/clarifications` | Input `{ explanation, version }` | Existing multi-need clarification response. Only an owner's active need awaiting clarification can be updated. |

Request progress includes, per need, `requiredQuantity`, `assignedQuantity`,
`acceptedQuantity`, `remainingQuantity`, and assignments. Each assignment
includes its reference, scope description, assigned/accepted quantities,
status, and outcomes. An outcome includes its reference, participant-reported
quantity, description, status, submission time, and version. The client does
not parse or display evidence metadata.

The request history route (`GET /api/v1/requests/{id}/history`) exposes only
`action` and `occurredAt` to requesters. The progress projection is used for the
timeline because it also identifies request/need/referral entities. It is
sorted newest first in the UI. Beneficiary progress deliberately omits
staff-only actor identities and reasons for request/referral events, and omits
outcome review-history events. A reason returned by the per-need history route
is shown only when that need is currently awaiting clarification.

## Authorization and safe wording

The client passes the selected request ID to the API and treats a 404/403 as
unavailable/denied. A local list filter is not an authorization boundary. A
participant report is labeled as a report, and accepted quantities are labeled
as accepted reports; the interface states that neither a report nor a review
independently proves assistance was delivered. Assistance remains arranged
outside the platform.

Clarification writes use the API-issued request version. On a timeout or server
failure after a write, the result is considered unconfirmed. The app asks the
beneficiary to refresh before taking another action and does not retry the
non-idempotent write automatically.

## API limitations retained by the client

- The beneficiary request-history endpoint hides decision reasons; only the
  active per-need clarification route provides the requested reason.
- Beneficiary progress omits actor identities, staff-only reasons, private
  evidence, and outcome review-history events. The app does not invent these
  events or fields.
- The current API has no beneficiary operation to reopen, revise, or resubmit a
  request solely because some quantity remains unresolved. The UI explains the
  unresolved amount and offers refresh to see later recorded updates; it does
  not claim a new service path exists.
- The legacy single-need update contract replaces the request description when
  answering clarification. The UI explicitly calls this “Update request
  description”; it does not portray this as a separate threaded reply.

## Verification scope

Fictional adapter tests cover projection mapping, history ordering, active
clarification reason loading, both supported clarification payloads, 404/401/
503 behavior, and no automatic retry after an unconfirmed write. Widget tests
and platform build/device coverage are reported separately from these API
adapter tests; they are not implied by this contract note.
