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

The production web build passed locally on 8 December 2026. All 55 web session tests passed. The first CI run completed the 5 navigation tests successfully and ran 13 role-workflow tests, but 4 viewport subcases failed because the test expected the text “Match and refer” while the actual page heading is “Match & refer.” The assertion is corrected; rerun the `Web checks` workflow and update this record with its result before treating browser coverage as passed. The Playwright driver did not finish starting in the local environment, so the viewport checks remain unverified locally.

## Known gaps

- Only headless Chromium is covered by the configured browser suite; Firefox, WebKit/Safari, Edge, physical devices and assistive-technology combinations have not been tested.
- The listed widths are viewport dimensions, not device certifications.
- The local browser-suite result is pending CI; no unrun browser or device coverage is claimed.
