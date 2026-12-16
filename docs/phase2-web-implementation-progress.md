# Phase 2 web implementation progress

**Related issue:** #210  
**Status:** working implementation; not ready to close or merge as complete. The #209 design approval and #49 hosting/security decisions have not been verified in this checkout.

## Implemented in this working change

- Added presentation-only host recognition for `admin.<domain>`, `charity.<domain>` and `requester.<domain>`. The production domain remains a placeholder; `admin.localhost`, `charity.localhost` and `requester.localhost` are enabled in Vite for local browser checks.
- Added role-specific entry content. Requester and charity hosts link to the existing signup routes; all three hosts use the existing sign-in route. Registration still uses the existing API contracts and still requires a separate sign-in.
- Filtered workspace navigation to the current host's workflow links while keeping account/sign-out available.
- Added wrong-host guidance. When a signed-in account's server-returned roles authorize another workspace, the page can link to that host. The destination still has to authenticate and authorize the user; the host label is not a permission.
- Prevented a host-mismatched workflow page from mounting. Existing page-level role checks and API authorization remain in place.
- Added mobile, tablet and desktop host-entry browser scenarios, wrong-host route guidance and retry, anonymous and wrong-role workflow gates, sign-out from denied-host guidance, registration-to-sign-in paths for requester and charity, and invalid-credential handling.

## Security and behavior boundaries

- No backend, API endpoint, request payload, response shape, database, authentication implementation, authorization rule or private evidence behavior was changed.
- No cookie domain, SameSite policy, CORS/origin policy, proxy destination, DNS, TLS or deployment setting was changed. Existing same-origin `/api/v1` requests remain unchanged.
- Cross-host session continuity is not implemented. Do not assume a shared session across subdomains or configure a domain-wide authentication cookie without the #49 review.
- Local host-entry verification requires HTTPS/TLS and proxy decisions for a real subdomain deployment. Vite aliases do not configure production hosting.

## Verification

- `npm run build` — passed.
- `npm run test:session` — passed, 62 tests.
- `python -m py_compile tests/test_navigation.py` — passed.
- `python -m unittest discover -s tests -p test_navigation.py` — passed, 13 browser tests.
- `python -m unittest discover -s tests -p test_role_workflows.py` — passed, 13 browser tests.
- Browser checks ran against the local Vite preview with Playwright's Chromium, Google Chrome for Testing 149.0.7827.55. The role-entry screens were checked at 390 × 844, 768 × 1024 and 1440 × 900; workflow browser checks include 320 × 740, 375 × 812, 768 × 1024 and 1280 × 800.
- Browser checks mock API responses. No deployed host, real backend integration, physical mobile device, TLS/proxy behavior or cross-subdomain cookie/session continuity was tested.
- `git diff --check` — passed after the final changes.

## Remaining entry gates and gaps

- Record explicit product-owner/team approval of the host-to-role map, visual identity and Phase 2 entry gate in #209.
- Obtain the #49 decisions for hostnames, HTTPS/proxy deployment, origin/antiforgery validation, and cookie/session scope before configuring production hosts.
- Confirm the referenced brand-kit files and accepted identity; they were not present in this checkout when this work began.
- Have the team review browser results and cover remaining primary workflows and failure states at the agreed viewports; the local suites are representative regression coverage, not exhaustive role-workflow or device certification.
- Review the requested design with the team and record feedback or deviations before calling #210 complete.
