# Phase 2 web implementation progress

**Related issue:** #210  
**Status:** the three-host React implementation is in place and locally verified. The #209 host map and Phase 2 design-entry gate are recorded as product-owner approved on 15 December 2026. #210 is not ready to be marked complete: the proposed visual identity still needs explicit approval, production host/session decisions remain open in #49, and the team/CI review is outstanding.

## Implemented

- Added presentation-only entry points for `admin.<domain>`, `charity.<domain>` and `requester.<domain>`, with `admin.localhost`, `charity.localhost` and `requester.localhost` enabled for local checks. Production domain names remain placeholders.
- Added role-specific landing content and sign-in/registration paths. The requester account-choice page offers both self-beneficiary and third-party requester registration; charity registration remains separate. Registration continues to require a separate sign-in and uses the existing routes/API contracts.
- Integrated the #218 requester web workflow into the requester host without duplicating its intake/progress implementation. Third-party requester registration, intake, own-request progress, approved report feedback and evidence-clearing UI remain in their existing requester components.
- Kept coordinator and administrator workflows on the admin host and the charity application, services/capacity, referrals and reporting workflows on the charity host.
- Kept the active workspace navigation available and scoped links to the current host using roles returned by the authenticated session. Removed cached/path-inferred roles from navigation decisions.
- Added host context to sign-in/registration, wrong-host and wrong-role guidance, and safe links that preserve an allowed destination route. Protected pages are not mounted on a mismatched host; host selection never grants access.
- Kept the existing shared components, React routes, Vite setup, API client and visual tokens. No broad rewrite or new runtime dependency was introduced.

## Security and behavior boundaries

- No backend code, API endpoint, HTTP method, request payload, response shape, database schema/query, authentication implementation, authorization rule or private-evidence handling was intentionally changed.
- No cookie domain, SameSite policy, CORS/origin policy, proxy destination, DNS, TLS or deployment setting was changed. Existing same-origin `/api/v1` requests and session/antiforgery behavior remain unchanged.
- Cross-host session continuity is not implemented or claimed. Do not configure a domain-wide authentication cookie or production subdomains without the #49 security/hosting decision.
- Local Vite host aliases do not configure or prove production DNS, TLS, reverse-proxy or session behavior.

## Verification

- `npm run build` — passed.
- `npm run test:session` — passed, 63 tests.
- `python -m py_compile tests/test_navigation.py tests/test_role_workflows.py` — passed.
- `python -m unittest discover -s tests -p test_navigation.py -v` — passed, 15 browser tests.
- `python -m unittest discover -s tests -p test_role_workflows.py -v` — passed, 18 browser tests.
- Browser checks ran against the local Vite preview using Playwright Chromium / Chrome for Testing 149.0.7827.55 on Windows. Host-entry scenarios covered 390 × 844, 768 × 1024 and 1440 × 900; workflow checks covered 320 × 740, 375 × 812, 390 × 844, 768 × 1024, 1280 × 800 and 1440 × 900, including touch emulation and keyboard navigation.
- Browser API responses were mocked with fictional data. No deployed host, real backend integration, physical phone/tablet, other browser engine, production TLS/proxy behavior or cross-subdomain cookie/session continuity was tested. CI/review checks have not yet been run for this working change.
- Chromium’s local run required bypassing the workstation proxy and explicitly resolving `.localhost` to loopback; those browser launch arguments are limited to the test harness.
- `git diff --check` — passed after the implementation changes.

## Remaining gates and known gaps

- The #209 proposal records product-owner approval of the host-to-role map and design-entry gate. Its proposed visual identity is explicitly still pending approval; the tracked brand-kit files exist, but their presence is not sign-off.
- Resolve #49’s production hostnames, HTTPS/proxy deployment, origin/antiforgery validation, and cookie/session scope before production configuration or cross-host login claims.
- Arabic/RTL presentation and terminology have not been validated against a product/accessibility decision. Browser checks are English-only and use emulated Chromium, not physical devices.
- Have the team review the implementation and recorded browser results, capture feedback/deviations, and run the required CI/review checks before closing #210. Local passing checks do not certify all workflows or devices.
