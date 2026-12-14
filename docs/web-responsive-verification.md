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
