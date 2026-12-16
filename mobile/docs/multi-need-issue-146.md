# Issue #146: multi-need mobile contract and screen mapping

## Verified API contract

The Flutter app uses the shared ASP.NET Core API and cookie session. `GET /api/v1/catalog/current?limit=100[&cursor=…]` is authorized for Beneficiary and RecipientRepresentative roles. It returns `{ items, nextCursor }`; each choice contains category/service identity, `standardVersionId`, and components with name, quantity, and unit. The endpoint filters to currently published service and standard versions. The client follows `nextCursor` until exhausted.

`POST /api/v1/requests` accepts `beneficiaryId`, `description`, `authorityConfirmed`, `sharingAgreed`, and `needs: [{ standardVersionId, quantity }]`. The handler requires the Beneficiary role, requires both confirmations, a nonblank description up to 4,000 characters, and 1–50 needs. The need service rejects nonpositive quantities, precision beyond three decimal places, duplicate standard version IDs, and quantities at or above 10^15. It rechecks that each selected version is current inside the transaction. A stale or missing catalog version returns HTTP 409; invalid inputs return 400; an unlinked beneficiary profile is concealed with 404; lack of the role is 403. The handler returns HTTP 201 and a request projection including generated `id`, `reference`, `status`, `isMultiNeed`, and recorded needs only after the transaction commits.

The client retrieves the antiforgery token from `GET /api/v1/auth/antiforgery`, sends its named header, and uses the existing Dio cookie session. It reuses the Phase 1 session/profile resolution: a registration profile hint is accepted only when tied to the current account; otherwise `/api/v1/beneficiaries` is queried and must resolve exactly one matching profile. It never invents a beneficiary ID. The API tests `WorkflowDbTests.MultiNeedSubmissionRecordsCurrentVersionsAndReadsHistoricalContents`, `MultiNeedSubmissionRejectsInvalidStaleAndUnlinkedProfilesAtomically`, and `WorkflowDbTests.CatalogApisPublishAndExposeOnlyCurrentVersionsToParticipants` cover creation, stale/invalid/unlinked submissions, historical version recording, current-catalog projection, and access restrictions.

## Figma mapping

The implementation references the supplied screen exports: `08 · Multi-Need Wizard (Phase 2).png` (Arabic RTL catalog, selected standards, component content and catalog status); `09 · Confirmations (Phase 1 & 2).png` (authority and necessary-sharing confirmations); `10 · Submission Progress & Recovery.png` (in-progress and uncertain outcome); and `11 · Submission Confirmation.png` (server reference/status and next navigation). They are rendered with the existing theme, header, cards and buttons; they are not embedded as UI assets. The flow adds a quantity edit step and a request description review because the API requires quantities and a description.

## Outcome handling

Catalog choices are version IDs, not user-created standards. Lines are distinct, removable and editable. A 409 marks the selection stale; refreshing catalog preserves quantities and requires replacing any no-longer-current line with a current choice. A write timeout or ambiguous 5xx is shown as unconfirmed, never as success, and is not retried automatically; the user is directed to My Requests to check before taking further action. Confirmed success is rendered only from the HTTP 201 response.

## Coverage boundary

Mobile tests use fictional response payloads and isolated adapters. No backend, web, database, Figma, GitHub issue or Project board was changed. Device/simulator coverage and check results are recorded in the implementation handoff.
