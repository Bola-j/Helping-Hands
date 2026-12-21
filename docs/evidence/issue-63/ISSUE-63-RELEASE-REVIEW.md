# Issue #63 — Release verification and closure review

## Release context

The initial single-host fictional-data demo is reported working by the project owner. The redesigned three-host release remains tracked in #228.

- Public site: https://hh-live.belgiumcentral.cloudapp.azure.com/
- Deployed commit: `baee5f86192aa13b85e95c3a2c691a47d7d1bb77`
- [Deployment](https://github.com/Bola-j/Helping-Hands/actions/runs/50869685688)
- [Web CI](https://github.com/Bola-j/Helping-Hands/actions/runs/50868959543) and [release verification](https://github.com/Bola-j/Helping-Hands/actions/runs/50868959252)
- Browser recorded in the saved results was Chromium 149.0.7827.55 on 21 December 2026.

## Recorded UI and API evidence

| Scenario | Recorded observation |
|---|---|
| Homepage and registration deep links | Direct navigation and refresh returned 200 |
| HTTPS and service readiness | Trusted HTTPS and 200 health/readiness responses |
| Registration | Fictional beneficiary, requester and charity registration returned 201 |
| Sign-in | Beneficiary, requester, charity and coordinator sign-in returned 204 and role navigation appeared |
| Role workspaces | Request, progress, charity application and coordinator pages loaded |
| Anonymous access | Protected API returned 401 |
| Role isolation | Beneficiary and requester staff catalog requests returned 403 |
| CSRF | Logout without token returned 400 |
| Private evidence | [#51 evidence](https://github.com/Bola-j/Helping-Hands/issues/51#issuecomment-7922113521) records owner access and unrelated/anonymous denial through the API |

## Workflow and operations review

The owner reports that the deployed workflows are working. Saved browser results show that the published service catalog had zero entries during the recorded submission attempt. The submission and subsequent review were therefore not demonstrated by those browser results.

The saved rollback rehearsal switched between two local static builds and checked deep links and read-only API connectivity. It did not establish an Azure previous-image rollback.

The owner reports the deployed system is working well. Separate saved evidence for container replacement persistence, paired database/evidence restore, production rollback, keyboard/mobile checks and actual email delivery was not included in the reviewed folder.

The project now uses Gmail SMTP. The original issue refers to Brevo. Record Gmail delivery confirmation and the provider change in the release decision when available. No email delivery is inferred from a successful signup.

## Closure decision

Recommend team review of the existing results and owner-reported working state. Record acceptance of any evidence limitations, the go-live decision, credit usage and the shutdown/cleanup owner before closing #63. Link the relevant recovery records from #51 and #227 where available.

## Supporting files

- ISSUE-62-VERIFICATION.md
- live-results.json
- workflow-results.json
- rollback-results.json
- 01-live-home.png
- 02-beneficiary-form.png
- 02-requester-form.png

## Interface evidence

The homepage presents requester, coordinator and charity entry points. The beneficiary form shows the service selector, quantity, optional supporting documents and consent controls. The requester form separates current needs, prior help and required confirmations. Both screenshots show the catalog's empty state during the recorded check.

![Public homepage](01-live-home.png)

![Beneficiary request form](02-beneficiary-form.png)

![Requester intake form](02-requester-form.png)

## Release decision checklist

- [ ] Team accepts the recorded scope and any outstanding evidence limitations.
- [ ] Link the applicable paired recovery and previous-image rollback records.
- [ ] Record Gmail SMTP inbox delivery confirmation.
- [ ] Record credit usage, shutdown date and cleanup owner.
- [ ] Record the team's go-live decision and date.

The saved JSON files contain the observed browser, catalog and local rollback results. The screenshots support the interface observations. The checklist remains available for the team to complete from its records.
