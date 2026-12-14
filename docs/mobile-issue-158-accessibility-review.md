# Mobile accessibility and RTL review — Issue #158

## Scope and verification status

This review covers the screens currently implemented in `mobile/` for beneficiary self-service. Third-party requester and charity Flutter workflows are deferred future candidates under the current repository instructions. This matrix covers the committed beneficiary-only mobile scope; no claim is made for screens that do not exist.

| Screen / flow | English / Arabic | Text scaling / overflow | Contrast / touch target evidence | iOS 18.6 iPhone 16 Pro Simulator | Android 16 API 36 AVD (`sdk gphone64 arm64`) | VoiceOver/TalkBack, keyboard, switch |
|---|---|---|---|---|---|---|
| 01 Welcome & language | iOS English and Arabic visual checks; Android Arabic live screen; brand stays English | iOS 82% accessibility size EN/AR; Android 2.0 font scale; widget tests at 1.5×/2×/2.2× and narrow viewport | Shared palette contrast tests; language/action controls have 48 px minimum targets | Default-size English screenshot; large Arabic and English visual checks; full scroll to actions | Arabic screen captured at default and 2.0 font scale; swiped to verify footer actions; UI hierarchy captured | Accessibility tree inspected; VoiceOver, keyboard and switch not run |
| 02 Create account | Arabic 82% visual check; English registration tests | Arabic 82% visual check and 2.2× widget scroll test; normal and narrow viewports tested | Shared contrast tokens; text fields/buttons use shared target sizing | Arabic labels, RTL order and scroll-to-actions visually checked at 82%; normal English geometry covered by widget tests | Not visually checked | VoiceOver/TalkBack, keyboard and switch not run |
| 03 Sign in | Arabic and English 82% visual checks; English state tests | Both locales visually checked at iOS 82%; 2.2× widget scroll test; narrow viewport tested | Shared contrast tokens; shared button/field sizing | Email/password fields, sign-in and create-account actions visually checked with scroll | Not visually checked | VoiceOver/TalkBack, keyboard and switch not run |
| 04 Session expired | English state tests; Arabic untested | Large scale untested | Shared contrast tokens; no screen-specific audit | Widget tests only | Not visually run; APK build only | Not run |
| 05 Beneficiary home | English content test; Arabic untested | Narrow viewport not specifically exercised on Home; shared layout tests only | Shared contrast tokens; bottom navigation and button min targets | Widget tests only | Not visually run; APK build only | Not run |
| 06 My requests list | EN and AR request-card alignment/reference direction tested | Narrow viewport tested; large scale untested | Shared contrast tokens; status/icon pairings not all audited | Widget tests only | Not visually run; APK build only | Not run |
| 07 Single-need request | English tests; Arabic screen-specific rendering untested | Narrow viewport tested; large scale untested | Shared contrast tokens; shared form/buttons | Widget tests only | Not visually run; APK build only | Not run |
| 08 Multi-need wizard (Phase 2) | English and Arabic RTL widget test | No large-scale-specific test | Shared contrast tokens; numeric field direction/alignment tested | Widget tests only | Not visually run; APK build only | Not run |
| 09 Confirmations | Flow tests in English; Arabic untested | Large scale untested | Shared palette only; screen-level pairs not audited | Widget tests only | Not visually run; APK build only | Not run |
| 10 Submission progress & recovery | Flow tests in English; Arabic untested | Large scale untested | Shared palette only; screen-level pairs not audited | Widget tests only | Not visually run; APK build only | Not run |
| 11 Submission confirmation | Server receipt tests in English; Arabic untested | Large scale untested | Shared palette only; screen-level pairs not audited | Widget tests only | Not visually run; APK build only | Not run |
| 12 Request details & progress (Phase 2) | English status/history and semantic progress tests; Arabic untested | No large-scale-specific test | Shared palette test; progress has localized label/value semantics | Widget tests only | Not visually run; APK build only | Not run |
| 13 Request history | English order/empty-history test; Arabic untested | Large scale untested | Shared palette only; screen-level pairs not audited | Widget tests only | Not visually run; APK build only | Not run |
| 14 Profile, language & sign out | English tests; Arabic screen-specific rendering untested | Large scale untested | Shared palette test; shared control sizing | Widget tests only | Not visually run; APK build only | Not run |

**Environment:** iPhone 16 Pro Simulator, iOS 18.6 and an Android 16 API 36 AVD were available. Flutter also lists a connected iPhone running iOS 26.0.1, but this review build was not installed/run on that physical device. Android live review covered the Welcome screen only. Widget tests and platform builds are automated checks and do not count as a full platform walkthrough. VoiceOver and TalkBack were not enabled; hardware-keyboard and switch-access navigation and physical-device testing remain unverified.

The saved iOS capture is the Arabic Welcome screen on iPhone 16 Pro. During this follow-up, iOS was also visually checked at a large accessibility text size in English and Arabic. Android was launched at Arabic Welcome on the API 36 emulator and checked at default and 2.0 system font scale. These were targeted visual checks, not a full-device-flow review.

![Arabic Welcome on iPhone 16 Pro Simulator](../mobile/docs/evidence/issue-158-iphone16pro-arabic-welcome.png)

![Arabic Welcome on Android 16 API 36 emulator](../mobile/docs/evidence/issue-158-android16-api36-arabic-welcome.png)

## Findings and fixes

| Finding | Severity | Expected vs. observed | Fix | Retest |
|---|---|---|---|---|
| Form fields and API references could inherit Arabic direction despite requiring Latin entry/reading order. | Moderate | English email/password, reference IDs, and numeric entry should remain LTR while their block aligns with the current locale; mixed text could render in confusing order. | Added explicit LTR direction for email/password, request references, and numeric quantity entry; LTR references align at the locale’s logical edge. Isolated references embedded in Arabic sentences use Unicode first-strong isolates. | Widget assertions cover Arabic request reference direction/alignment and form regressions; all Flutter tests run below. |
| A fixed left alignment on the multi-need numeric control would put the value on the wrong edge in RTL. | Minor | Arabic layout should align the field value to the RTL edge while preserving Western numeric entry order. | Kept the field’s text direction LTR and made its alignment locale-aware. | Included in `flutter test`; no manual multi-need simulator walkthrough. |
| Warning labels/icons used a foreground color with only 4.26:1 contrast on the peach warning surface. | Moderate | Normal-size text must reach 4.5:1 contrast. | Darkened the centralized warning token to `#75470D`; measured contrast on peach is 5.77:1. | Automated palette contrast regression added. |
| Some empty/error/success/navigation icons were visually oversized relative to their accompanying text and cards. | Minor | Supporting icons should be subordinate and consistent with component scale. | Normalized supporting icons to 14–32 px, success illustration to 40 px, bottom-navigation icons to 20 px, and small SVG marks to 16 px. Kept icon controls at least 48 px touch size. | Flutter widget suite and iOS Welcome visual check; detailed per-screen visual review remains outstanding. |
| Several headings and body blocks were aligned to physical “end,” producing inconsistent English/Arabic alignment. | Moderate | Natural copy should align to logical start: left in English, right in Arabic. | Replaced physical-end alignments with directional start alignment, kept the registration footer’s sign-in action concise enough to stay on one line, and set consistent focus/touch dimensions on shared controls. | English and Arabic widget regressions plus 2× text-scale Welcome check. |
| Accessibility-size text could be covered by fixed footer actions on Welcome, Create Account, and Sign In; the Welcome language option also split “English” across lines. | Moderate | All fields and actions should remain reachable without one fixed area covering another; language names should remain readable in their own scripts. | At large text scales, Welcome, Create Account, and Sign In now scroll as full pages. The language choices stack vertically above the accessibility text threshold so English retains a single readable word. The standard-size design layout is preserved. | Widget tests at 2.0×/2.2× reach the Welcome actions, registration action, sign-in password and submit; iOS 18.6 visual review at 82% and Android API 36 at 2.0 font scale confirmed the scrollable Welcome actions. The app's system text preference was restored afterwards. |

## Contrast evidence

Ratios are computed from the centralized approved brand tokens using WCAG relative luminance. For normal text, the target is 4.5:1.

| Foreground / background | Ratio | Result |
|---|---:|---|
| Ink `#282521` / cream `#F7F1E7` | 13.58:1 | Pass |
| Muted `#756C63` / cream `#F7F1E7` | 4.58:1 | Pass |
| Action `#A9432D` / white `#FFFDFA` | 5.86:1 | Pass |
| Warning `#75470D` / peach `#F0D8C8` | 5.77:1 | Pass |
| Error `#A33D32` / peach `#F0D8C8` | 5.71:1 | Pass |

The source token test checks ink/cream, muted/cream, action/white, warning/peach, and error/peach. Contrast for every individual text/icon combination on every screen has not been manually audited.

## Layout, text scaling, and semantics notes

- Content uses locale-directional `TextAlign.start` / `CrossAxisAlignment.start` for natural copy. Latin credentials and identifiers retain LTR shaping; the app brand remains “Helping Hands” in English in Arabic mode.
- Arabic digits are localized for request metadata and API quantities where rendered as localized numeric values. User input and API identifiers are not rewritten.
- Shared language and bottom-navigation controls expose semantic labels/selection and have 48 px minimum targets. Buttons now have a 48 px minimum height while allowing expansion for larger text; fields and selection controls retain responsive layouts.
- Progress indicators expose localized semantics for accepted percentage.
- Automated widget coverage includes Arabic request-card direction/bidi, Arabic Welcome direction at 2× text scaling, 2.2× scroll reachability for Welcome/Create Account/Sign In, English language-option wrapping, narrow viewport coverage and existing form/navigation/state tests. Automated tests do not substitute for VoiceOver/TalkBack validation.
- The iOS large-text review checked the Welcome, Create Account and Sign In screens only; Android large-text review checked Welcome only. Other screens and long user/API strings may wrap differently at large accessibility sizes and remain unverified on devices.

## Remaining verification

1. Manually traverse all 14 implemented screens at default and large text sizes on both platforms; only Welcome/Create Account/Sign In were manually reviewed on iOS, and only Welcome on Android.
2. Operate VoiceOver and TalkBack on a device/simulator, including form labels/errors, request status/history, and navigation focus order. The available accessibility trees were inspected, but no screen reader was run.
3. Check keyboard and switch-access navigation on supported hardware/configurations.
4. Review contrast and Arabic/English mixed strings on every state, including long user-generated descriptions and all status colors.
5. Add Android emulator/physical device coverage when one is available.

These items are recorded as unverified, not passed.

## Checks actually run

- `dart format lib test` — completed; 87 Dart files checked, touched files formatted.
- `flutter analyze` — passed with no issues.
- `flutter test` — passed, 109 tests, including high-text reachability regressions.
- `flutter build ios --simulator --no-codesign` — passed; simulator app built and installed/launched on iPhone 16 Pro, iOS 18.6.
- `flutter build apk --debug` — passed; Android debug APK built, installed and launched on the Android 16 API 36 AVD. Android UI hierarchy was dumped and the Arabic Welcome screen was visually checked at default and 2.0 system font scale.
- `git diff --check` — passed.

The simulator capture demonstrates that single Welcome screen only. No manual VoiceOver, TalkBack, keyboard, or switch-access session was performed.
