# Third-party requester API: work in progress

The endpoints below describe the implementation for ticket #217. The [development rehearsal](third-party-requester-rehearsal.md) records the live API journey and the authenticated charity and coordinator browser checks.

`POST /api/v1/auth/register/requester` creates an account with the `ThirdPartyRequester` role; it does not sign the user in. The existing login and antiforgery endpoints apply. The `ThirdPartyIntake` migration creates the role if it does not exist; the development seed also ensures it exists. The legacy `Requester` role gains no access.

An authenticated third-party requester can call `GET /api/v1/catalog/current` and submit `POST /api/v1/requester/intakes` with an `Idempotency-Key` header of at most 128 characters. The JSON body contains `displayName`, optional `contactDetails`, `isFamily`, `description`, `authorityConfirmed`, `sharingAgreed`, `needs` (standard version and quantity), and optional `priorHelpDescription`, `priorHelpQuantity` and `priorHelpDate`. Quantity or date for prior help requires a description. Prior help is a separate claim and does not change the requested quantities.

The response contains `id` and `reference`. Repeating the same payload with the same key and account returns the same receipt; a different payload with that key returns 409. Invalid input returns 400 and stale selections return 409 without a partial case. `GET /api/v1/requester/intakes/{id}` returns the receipt only to its submitter. `GET /api/v1/requester/requests` pages owned submissions using `cursor`, `limit` (1–100, default 25) and `X-Next-Cursor`; `GET /api/v1/requester/requests/{id}/progress` returns a requester-safe request, needs, reports, cleared files, feedback and history.

Prior-help evidence is uploaded to `POST /api/v1/requester/intakes/{id}/prior-help-attachments` as one multipart `file` (PDF, JPEG or PNG, at most 10 MiB). `GET /api/v1/prior-help-attachments/{id}/content` permits the submitting requester or coordinator. Coordinators inspect an intake through `GET /api/v1/coordinator/intakes/{id}` and may link an existing beneficiary while submitted through `POST /api/v1/coordinator/intakes/{id}/beneficiary-link`, providing `beneficiaryId`, request `version` and `reason`. The original case remains recorded.

Coordinators control outcome-file visibility with `POST /api/v1/coordinator/attachments/{id}/requester-clearance` and `{ cleared, version }`. A requester can download only cleared outcome evidence associated with their own submission and an approved helping organization. Revocation removes that access.

For an accepted report, the submitter may call `POST /api/v1/requester/intakes/{id}/outcomes/{outcomeId}/feedback` with `choice` (`Confirmed` or `Disputed`), `reason` (required for a dispute), and request `version`. The response includes feedback `id` and the new request `version`. Coordinators see feedback at `GET /api/v1/coordinator/intakes/{id}/feedback` and can uphold a dispute using `POST /api/v1/coordinator/feedback/{feedbackId}/uphold` with `reason` and request `version`. An open dispute reopens a completed request and blocks allocation, acceptance and completion; coordinator resolution and another explicit closure retain history. Reports and reviews are not independent proof.

| Operation | Requester | Coordinator / administrator | Other accounts |
| --- | --- | --- | --- |
| Submit and read requester intake or progress | Own account's submissions only | Uses coordinator review and existing staff request views | Denied |
| Review duplicates and link beneficiary | Denied | Allowed with current request version and reason while submitted | Denied |
| Prior-help attachment | Upload and download own | Download for review | Denied |
| Outcome evidence | Download only explicitly cleared evidence for own submission and approved organization | Clear, revoke and download | Existing referral-member rules apply |
| Confirm or dispute accepted outcome | Own submission only | Review and uphold with rationale | Denied |
| Allocate, accept outcome or close | Denied | Allowed under existing rules when no dispute is open | Existing referral-member reporting rules apply |

All state-changing endpoints use the existing antiforgery contract. A version mismatch returns 409; clients should refresh the request before retrying. A missing or unrelated protected resource returns 404. Private file responses use `Cache-Control: no-store`; clients must not treat reports as independently verified delivery.
