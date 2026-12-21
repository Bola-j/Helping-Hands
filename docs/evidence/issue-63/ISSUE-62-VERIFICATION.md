# Issue 62 — Live web deployment verification

## Result

Deployment, browser navigation, sign-in and access controls passed. Full live beneficiary/requester submission remains blocked because the published service catalog contains zero entries. No production catalog entries were created or published for this test.

## Release and environment

- Site https://hh-live.belgiumcentral.cloudapp.azure.com/
- Tested 21 December 2026 UTC, Chromium 149.0.7827.55 via Playwright.
- [Web CI](https://github.com/Bola-j/Helping-Hands/actions/runs/50868959543) and [release verification](https://github.com/Bola-j/Helping-Hands/actions/runs/50868959252) passed.
- [Deployment](https://github.com/Bola-j/Helping-Hands/actions/runs/50869685688) succeeded for `baee5f86192aa13b85e95c3a2c691a47d7d1bb77`. Encrypted backup, deployment and temporary access cleanup passed.
- The live JavaScript asset matched the locally rebuilt source byte for byte. The source revision `134ab7b8621141b87ef51b210374fb20d85019ef` has no web changes relative to the deployed commit.

## Live browser results

| Check | Result |
| --- | --- |
| Homepage, login and three registration routes | 200 on direct navigation and refresh |
| HTTPS and same-origin health/readiness | Browser trusted HTTPS; both endpoints returned 200 |
| Beneficiary, requester, charity signup | 201 each using fictional accounts |
| Beneficiary, requester, charity, coordinator sign-in | 204 each; role-specific navigation appeared |
| Beneficiary request and progress pages | Loaded |
| Requester intake and request list | Loaded |
| Charity application page | Loaded |
| Coordinator application and follow-up pages | Loaded |
| Anonymous /auth/me | 401 |
| Beneficiary opening coordinator workspace | Access not available |
| Beneficiary and requester accessing staff catalog API | 403 |
| Authenticated logout POST without CSRF token | 400 |
| Beneficiary and requester submit | Blocked. Catalog returned 200 with zero items; forms require a published service. |

Fictional accounts were created in the demo database. Test passwords and session tokens are excluded. No real aid data was used. Signup triggers welcome-email attempts to reserved test addresses.

The [API closure evidence for #51](https://github.com/Bola-j/Helping-Hands/issues/51#issuecomment-7922113521) also records private evidence owner access and unrelated/anonymous denial. That test used the API, not a browser upload.

## Web rollback rehearsal

Locally built the current web source and previous deployed web source `dfd7faff3117e7c8834afe28b9672cbfb662828f`. The current bundle was `index--g19oo1o.js` and the previous bundle was `index-T5S8_V7g.js`.

An isolated loopback static server switched from the current build to the previous build. Both served the homepage, login and all three registration deep links with 200. Both reached read-only API readiness and antiforgery endpoints through a local proxy with 200. The server and browser were stopped afterward.

This rehearsed a static build switch using SPA fallback. It did not roll back Azure, exercise the production Nginx/Caddy configuration, or verify authenticated writes after rollback.

## Evidence files

- `live-results.json` — browser results, including the initially blocked submission attempt.
- `workflow-results.json` — catalog counts and role-denial checks.
- `rollback-results.json` — local build switch results.
- `01-live-home.png`, `02-beneficiary-form.png`, `02-requester-form.png` — sanitized screenshots.

## Closure recommendation

Record the empty catalog as a live demo data limitation. To verify end-to-end submissions, an authorized operator must publish suitable fictional service standards or provide an approved isolated environment with those standards. Then run the two submission flows and verify the resulting progress. Avoid changing shared catalog data solely for this check without owner approval.

The initial single-host deployment is verified. The future three-host redesign remains outside #62.
