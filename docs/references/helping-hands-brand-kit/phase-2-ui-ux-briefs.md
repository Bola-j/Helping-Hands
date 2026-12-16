# Phase 2 UI/UX briefs

These briefs guide [web design #209](https://github.com/Bola-j/Helping-Hands/issues/209), [web implementation #210](https://github.com/Bola-j/Helping-Hands/issues/210), [requester web #218](https://github.com/Bola-j/Helping-Hands/issues/218), and [Flutter brand alignment #211](https://github.com/Bola-j/Helping-Hands/issues/211). Use the [brand identity](brand-identity.md), [visual board](brand-board.html), [design tokens](design-tokens.css), and [assets](assets/) as the shared reference. The revised three-host design direction was approved by the product owner on 15 December 2026 under #209; final brand-identity approval remains separate.

## #209 — Web redesign brief

Design a clear entry and account journey for each of three role-specific web hosts: `admin.<domain>` for coordinators/administrators, `charity.<domain>` for charity applicants/representatives, and `requester.<domain>` for beneficiary and third-party requester browser journeys. The production domain is undecided. Third-party requester Flutter #142 and web #218 are separate delivery tickets, both dependent on API #217.

The current website puts beneficiary registration, charity registration and a shared sign-in on one host (`/register/beneficiary`, `/register/charity`, `/login`). Its shared account navigation asks people to choose their role, and successful beneficiary registration sends them to a separate sign-in step. This makes the entry path inconvenient and leaves the next action easy to miss. Design host-specific landing, registration (where that role can register), sign-in, post-registration and post-sign-in paths. Show what happens when someone arrives on the wrong host or signs in with an account that cannot use it. Preserve the actual registration/session contract unless a separate API change is agreed.

Provide reviewable maps and screen designs for the core requester, charity and admin journeys, at phone, tablet and desktop sizes. Include validation, loading, empty, access-denied, conflict and service-unavailable states. Use the brand kit's English-led voice, mark, palette and typography; plan Arabic RTL layouts and accessible keyboard/touch behavior. Record the host-to-role map, auth/session assumptions, feedback and approval before Phase 2 implementation.

## #210 — Web implementation brief

Implement the approved #209 designs and host-specific account entry points. Route each host to the appropriate navigation and registration/sign-in context, with a clear route to the correct host when needed. Keep role and record authorization in the API; a hostname must not grant access. Coordinate cookie, origin, antiforgery and redirect decisions with hosting/security #49 before deploying across hosts.

Carry the approved brand consistently through forms, workspaces and status messages while keeping charity capacity and referral/outcome work on the web. Verify the full registration-to-sign-in-to-workspace journey for each applicable role, including invalid credentials, wrong-host access and failure states, at the agreed viewports. Link implementation evidence and any deviations from #209.

## #211 — Flutter brand alignment brief

Apply the same approved identity to beneficiary and third-party requester Flutter journeys using native layout conventions. Review the existing mobile mark, fonts, colors, app icon and launch treatment against the brand kit; keep their provenance and license information. Check Android and iOS surfaces, text scaling, contrast, Arabic font fallback and RTL reading order. Align terms and account guidance with the approved web design while keeping the Flutter journeys suited to mobile.

## Reference checklist

- [Brand identity and voice](brand-identity.md): positioning, wording, logo rules, colors, fonts and localization.
- [Visual brand board](brand-board.html): review the overall direction before designing screens.
- [Design tokens](design-tokens.css) and [logo assets](assets/): starting points for consistent implementation; adapt tokens to each client framework.
- [Phase 2 delivery plan](../../phase1-closure-and-phase2-plan.md): approval gate, scope and dependencies.
- [Current web entry routes](../../../web/src/main.jsx) and [account navigation](../../../web/src/auth/AuthShell.jsx): baseline to improve, not a design to copy.
