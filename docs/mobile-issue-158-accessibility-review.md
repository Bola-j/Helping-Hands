# Mobile accessibility and RTL review — Issue #158

## Scope and verification status

This review covers the screens currently implemented in `mobile/` for beneficiary self-service. Third-party requester and charity Flutter workflows are deferred future candidates under the current repository instructions. This matrix covers the committed beneficiary-only mobile scope; no claim is made for screens that do not exist.

| Screen / flow | English / Arabic | Text scaling / overflow | Contrast / touch target evidence | iOS 18.6 iPhone 16 Pro Simulator | Android | VoiceOver/TalkBack, keyboard, switch |
|---|---|---|---|---|---|---|
| 01 Welcome & language | EN and AR widget assertions; brand remains English | EN 1.5×, AR 2× and narrow viewport tested | Shared palette contrast test; language/action controls min 48 px | Arabic visual spot-check and screenshot after edits | Not visually run; APK build only | Not run |
| 02 Create account | English registration tests; Arabic screen-specific rendering untested | 390×884 and narrow viewport exercised; large scale untested | Shared contrast tokens; text fields/buttons use shared target sizing | Widget tests only | Not visually run; APK build only | Not run |
| 03 Sign in | English tests; Arabic screen-specific rendering untested | Narrow viewport tested; large scale untested | Shared contrast tokens; shared button/field sizing | Widget tests only | Not visually run; APK build only | Not run |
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

**Environment:** iPhone 16 Pro Simulator, iOS 18.6 is available. Flutter also lists a connected iPhone running iOS 26.0.1, but I did not install/run this review build on that physical device. No Android device/emulator is attached. `flutter test` and a platform build are automated checks and do not count as Android visual or assistive-technology review. VoiceOver, TalkBack, keyboard navigation, switch access, and physical-device testing remain unverified.

The post-change iOS visual capture is the Arabic Welcome screen on the iPhone 16 Pro Simulator. It shows the English “Helping Hands” mark, right-aligned Arabic headings/body, and appropriately sized language/scope icons. This is a visual spot-check of that screen only; it is not a full-device-flow review.

![Arabic Welcome on iPhone 16 Pro Simulator](../mobile/docs/evidence/issue-158-iphone16pro-arabic-welcome.png)

## Findings and fixes

| Finding | Severity | Expected vs. observed | Fix | Retest |
|---|---|---|---|---|
| Form fields and API references could inherit Arabic direction despite requiring Latin entry/reading order. | Moderate | English email/password, reference IDs, and numeric entry should remain LTR while their block aligns with the current locale; mixed text could render in confusing order. | Added explicit LTR direction for email/password, request references, and numeric quantity entry; LTR references align at the locale’s logical edge. Isolated references embedded in Arabic sentences use Unicode first-strong isolates. | Widget assertions cover Arabic request reference direction/alignment and form regressions; all Flutter tests run below. |
| A fixed left alignment on the multi-need numeric control would put the value on the wrong edge in RTL. | Minor | Arabic layout should align the field value to the RTL edge while preserving Western numeric entry order. | Kept the field’s text direction LTR and made its alignment locale-aware. | Included in `flutter test`; no manual multi-need simulator walkthrough. |
| Warning labels/icons used a foreground color with only 4.26:1 contrast on the peach warning surface. | Moderate | Normal-size text must reach 4.5:1 contrast. | Darkened the centralized warning token to `#75470D`; measured contrast on peach is 5.77:1. | Automated palette contrast regression added. |
| Some empty/error/success/navigation icons were visually oversized relative to their accompanying text and cards. | Minor | Supporting icons should be subordinate and consistent with component scale. | Normalized supporting icons to 14–32 px, success illustration to 40 px, bottom-navigation icons to 20 px, and small SVG marks to 16 px. Kept icon controls at least 48 px touch size. | Flutter widget suite and iOS Welcome visual check; detailed per-screen visual review remains outstanding. |
| Several headings and body blocks were aligned to physical “end,” producing inconsistent English/Arabic alignment. | Moderate | Natural copy should align to logical start: left in English, right in Arabic. | Replaced physical-end alignments with directional start alignment, kept the registration footer’s sign-in action concise enough to stay on one line, and set consistent focus/touch dimensions on shared controls. | English and Arabic widget regressions plus 2× text-scale Welcome check. |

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
- Automated widget coverage includes Arabic request-card direction/bidi, Arabic Welcome direction at 2× text scaling, narrow viewport coverage and existing form/navigation/state tests. Automated tests do not substitute for VoiceOver/TalkBack validation.
- Some compact status text and long user/API strings may wrap differently at large accessibility sizes; the listed tests assert no framework overflow for exercised configurations, not every string/device combination.

## Remaining verification

1. Manually traverse all 14 implemented screens at default and large text sizes on iOS and Android.
2. Operate VoiceOver and TalkBack on a device/simulator, including form labels/errors, request status/history, and navigation focus order.
3. Check keyboard and switch-access navigation on supported hardware/configurations.
4. Review contrast and Arabic/English mixed strings on every state, including long user-generated descriptions and all status colors.
5. Add Android emulator/physical device coverage when one is available.

These items are recorded as unverified, not passed.

## Checks actually run

- `dart format lib test` — completed; 87 Dart files checked, only the touched files formatted.
- `flutter analyze` — passed with no issues.
- `flutter test` — passed, 106 tests.
- `flutter build ios --simulator --no-codesign` — passed; simulator app built.
- `flutter run -d iPhone 16 Pro` — launched the app on the iOS 18.6 Simulator; captured the Arabic Welcome screen at `mobile/docs/evidence/issue-158-iphone16pro-arabic-welcome.png`.
- `flutter build apk --debug` — passed; Android debug APK compiled. There was no Android runtime available for device/emulator review.
- `git diff --check` — passed.

The simulator capture demonstrates that single Welcome screen only. No manual VoiceOver, TalkBack, keyboard, or switch-access session was performed.
