# Web responsive verification — issue #141

## Coverage configured

The browser suite uses Playwright Chromium in headless mode. It checks these CSS viewport sizes:

| Profile | Width × height |
| --- | ---: |
| Narrow phone | 320 × 740 |
| Phone | 375 × 812 |
| Tablet | 768 × 1024 |
| Desktop | 1280 × 800 |

The role-workflow browser tests cover the beneficiary request and progress pages, charity application, services and referrals pages, and coordinator request review, matching, follow-up, standards and applications pages for horizontal overflow. They also exercise request submission by keyboard at phone, tablet and desktop sizes; the coordinator's evidence link and closure confirmation at phone size; and an API-forbidden error state at phone, tablet and desktop sizes.

## Execution record

The production web build passed locally on 8 December 2026, with all 55 web session tests passing. The first CI browser run exposed four viewport assertion failures caused by expecting “Match and refer” instead of the page heading “Match & refer.” The corrected assertions ran on PR #208 head `779b84d05d82e0215ce66fe6ec66fb67792b69e2`: [Web checks run 47937831845](https://github.com/Bola-j/Helping-Hands/actions/runs/47937831845) completed successfully with 5 navigation, 13 role-workflow browser and 3 proxy tests. [PR #208](https://github.com/Bola-j/Helping-Hands/pull/208) merged on 7 December 2026. The local Playwright driver did not finish starting, so the browser result is CI evidence rather than a local browser pass.

## Known gaps

- Only headless Chromium is covered by the configured browser suite; Firefox, WebKit/Safari, Edge, physical devices and assistive-technology combinations have not been tested.
- The listed widths are viewport dimensions, not device certifications.
- The passing CI browser result covers only the configured headless Chromium viewports; no unrun browser or device coverage is claimed.

## Whole-web Arabic and brand verification — 17 December 2026

The React web UI now uses the Helping Hands brand-kit palette, Manrope/DM Sans typography, Noto Sans Arabic, the supplied brand mark with its English wordmark, and a persisted English/Arabic language control. Arabic sets the document language and right-to-left direction, mirrors navigation and reading order, and keeps coded values such as email addresses and request references left-to-right. User-entered names and descriptions remain as entered.

### Execution record

- `npm run build` passed.
- `npm run test:session` passed all 63 session and component tests.
- `python tests/test_navigation.py -v` passed all 15 browser navigation tests.
- `python tests/test_role_workflows.py -v` passed all 18 role workflow browser tests, including requester intake, safe retry, requester feedback, denial, and responsive/failure states.
- Local regression browser: headless Playwright Chromium 149.0.7827.55. Final Arabic route/host smoke: headless Google Chrome 159.0.8154.59.
- Arabic route smoke: 20 public, registration, beneficiary, charity, coordinator, requester, and demo routes at 375 × 812, 768 × 1024, and 1440 × 900 (60 route/viewport checks). Every route set `lang="ar"` and `dir="rtl"`, had no JavaScript page error, and had no document-width overflow.
- Arabic host-entry smoke: requester, charity, and admin `.localhost` hosts at the same three viewport sizes (9 checks); all rendered the expected Arabic workspace heading without horizontal overflow or JavaScript errors.
- Final Arabic smoke on the built site covered the 20 routes and three role-host entry points at all three viewports (69 checks); all had Arabic RTL, no document-width overflow, no JavaScript errors, and each host landing displayed the loaded brand mark.
- The language switch was exercised from requester registration; it persisted Arabic and rendered the Arabic heading in RTL.
- The final brand mark and wordmark were visually checked in the Arabic requester registration header; the PNG mark loaded successfully in the built site.

The route and host-entry Arabic smoke used an isolated API response that denies unauthenticated access. The 18 workflow browser tests used fictional API fixtures in English. Production API behavior was not changed or exercised by these checks.

### Known gaps

- Authenticated Arabic workflows against the API have not been independently rehearsed; current record values and user-entered names/descriptions are intentionally shown as supplied.
- Production DNS, origin, cookie, and redirect behavior for real subdomains remains unverified; `.localhost` is a local presentation-routing check only.
- The web Dockerfile now copies the approved public brand asset. A Docker image build could not be verified because Docker Desktop did not make its engine available in this environment.
- Firefox, WebKit/Safari, Edge, physical devices, and assistive-technology combinations remain untested. The widths above are viewport checks, not device certifications.
