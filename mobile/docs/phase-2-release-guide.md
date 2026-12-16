# Phase 2 mobile build and release guide

## Automated checks

The [Flutter checks workflow](../../.github/workflows/flutter-ci.yml) runs on
pull requests, pushes to `main` or `phase2/mobile-*` branches, and manual
dispatch. It checks formatting,
analyzes the app, and runs the complete `test/` suite on Linux before building
the Android debug APK. The suite includes beneficiary registration, session,
single and multi-need requests, request progress, and third-party requester
registration, intake, ownership and failure handling. The macOS job builds an
unsigned iOS release app. Neither job publishes or signs a distribution build.

The workflow pins Flutter 3.44.3 (Dart 3.12.2); Android uses Java 17 and the
Gradle wrapper and Android plugin versions in `android/`. iOS requires a
macOS runner with Xcode and the project's iOS deployment target (14.0).
GitHub-hosted macOS capacity, minutes and Xcode image availability depend on
the repository account. A failed or unavailable runner is not a passed build.

Build numbers in CI use the workflow run number; the package version comes
from `pubspec.yaml`. Each build job records the checked-out commit, version,
build number, output path, size and SHA-256 in its run summary. The iOS digest
is for the unsigned app executable, not an IPA. Pull request runs can check
out a merge commit; use the recorded checked-out SHA when comparing evidence.
Build outputs exist only on the runner and are not uploaded. Their retention
ends with the job; run logs and summaries follow the repository's Actions
retention settings. No downloadable artifact or distribution is produced.

For a reviewed revision, open the Actions run and record its URL, checked-out
SHA, run number, job conclusions and build evidence. The
[Flutter run 80](https://github.com/Bola-j/Helping-Hands/actions/runs/49782666511)
passed for `d423123`, including formatting, analysis, tests, Android build,
unsigned iOS build and both evidence steps. It retained no downloadable
artifacts. The earlier [run 79](https://github.com/Bola-j/Helping-Hands/actions/runs/49688667244)
passed for the `d7a688a` baseline. Check the run for any subsequent revision.

## Local reproduction

From `mobile/`, with Flutter 3.44.3:

```sh
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --fatal-infos
flutter test --reporter expanded
flutter build apk --debug --no-pub --build-number=1
# On macOS with Xcode:
flutter build ios --release --no-codesign --no-pub --build-number=1
GITHUB_RUN_NUMBER=1 bash tool/record_build_evidence.sh \
  "Android debug APK" build/app/outputs/flutter-apk/app-debug.apk
```

Use a fresh, increasing build number for each release candidate on its
distribution channel; CI run numbers alone do not guarantee store uniqueness.
Record the commit with `git rev-parse HEAD` and whether the tree is dirty.
The unsigned iOS app is not installable on a physical device as a store IPA.
For a simulator rehearsal, use `flutter build ios --simulator --no-codesign`
or `flutter run` with the selected simulator.

## Isolated smoke rehearsal

Use the disposable local API and fictional data described in the
[Phase 1 demo guide](phase-1-demo-guide.md). Configure a trusted HTTPS test
endpoint with `API_BASE_URL`; never point smoke tests at shared or production
data. Use separate fictional accounts on Android and iOS. On Android forward
the local port with `adb -s <serial> reverse tcp:<port> tcp:<port>`.
Keep certificate and hostname verification enabled.

1. Register and sign in as a beneficiary. Submit a single need, then a
   multi-need request using current catalog standards and both confirmations.
   Open the returned requests and inspect authorized progress and history.
2. Sign out and register a separate third-party requester. Sign in, submit for
   another fictional person with authority and sharing confirmations, then
   inspect only that requester's submissions and progress.
3. Record platform, OS, device, date, commit, build number, returned fictional
   references and actual results. Check validation, expiry, denied access,
   conflicts and uncertain writes using the focused tests in `test/`.
   Never retry an uncertain write automatically. Record any untested manual
   path as such.

The native API tests in `integration_test/` write fictional records. Run them
only with an isolated disposable API/database and the test TLS configuration
described in [the mobile README](../README.md). They are not run by hosted CI
because they require that environment and a device.

For the Phase 2 smoke test, seed a published fictional catalog standard and
create a local, untracked Dart defines file containing `API_BASE_URL` for the
localhost HTTPS endpoint and `API_CERTIFICATE_BASE64` for its public test
certificate. Do not include a private key or credentials. With the API and
database isolated, run the following once per device from `mobile/`.

```sh
# Android only, when using a local API on the host
adb -s <android-serial> reverse tcp:<port> tcp:<port>
flutter test integration_test/phase_2_release_smoke_test.dart -d <device-id> \
  --dart-define-from-file=<local-defines-file> \
  --dart-define=ALLOW_DISPOSABLE_API_TESTS=true
```

The test requires explicit opt-in and a localhost HTTPS origin. It creates
separate fictional accounts, signs in, submits a catalog need, checks returned
progress and history, verifies the requester's own list, and signs out. It
does not exercise screen gestures or screen readers. The Phase 2 smoke covers
one need per submission; multi-line editing and failure paths are covered by
the unit and widget suite.

## Release preparation

1. Select an approved commit and version in `pubspec.yaml`; allocate the
   Android version code and iOS build number with the release owner.
2. Confirm the API HTTPS origin and environment. Supply `API_BASE_URL` with
   `--dart-define` at build time. Values embedded in an app are public; never
   embed credentials, tokens or private certificate keys. Verify the selected
   environment with fictional data.
3. Obtain the team's approved Android keystore and passwords and Apple
   certificate, provisioning profile, team and bundle identifier through
   protected secret storage. Configure signing in the release environment
   before building a distributable. The current Android release Gradle
   configuration uses debug signing for local runs and is **not** a store
   signing configuration. Never commit keystores, passwords, certificates
   containing private keys, profiles or secret environment files.
   For a separately approved release workflow, store the Android keystore,
   alias and passwords, and the Apple signing certificate, password and
   provisioning profile in protected environment secrets. Limit access to
   the release job and require environment approval. These secrets are not
   configured or used by the current checks workflow.
4. After release approval, build the appropriate signed Android AAB/APK and
   iOS archive/IPA using the approved signing and export settings. Record
   channel, version, build number, commit, digest, retention and reviewer.
   Use only team-approved distribution accounts. This workflow does not
   perform signing, upload, publication or deployment.

## Distribution decision and evidence

The [Phase 2 plan](../../docs/phase1-closure-and-phase2-plan.md) leaves the
course definition of live deployment open: hosted services, mobile beta
distribution, or store release. Obtain the instructor's decision before
claiming beta distribution satisfies the course. Android/iOS builds and
simulator rehearsals are not distribution. No signed artifact, Play track,
TestFlight build or store release is created by this procedure.

If the team separately approves artifact retention or distribution, agree
the destination, access and retention first. Record the actual channel,
build identifier, approval and evidence links after upload. Until then,
distribution and physical device verification remain unverified.

### Review gates

| Gate | Evidence or decision needed |
|---|---|
| Local regression | See the local verification table below. Native smoke tests use an isolated API and fictional data. |
| Hosted CI | Run the workflow on the proposed revision and record both job conclusions and the checked-out SHA. Run 79 covers the existing `main` baseline only. |
| Artifact retention | Current jobs record hashes and discard build outputs. Obtain approval for a destination and retention period if reviewers require downloadable artifacts. |
| Course distribution | The instructor or course rubric must identify whether beta, store, or hosted service deployment satisfies the requirement. The team must approve any signing and distribution account before release. |
| Review | Have the project reviewer assess the evidence and unresolved release decisions before closing #145. |

### Regression evidence map

The hosted test job runs all files under `test/`. These are examples of the
checks reviewers can inspect alongside the local native smoke results.

| Area | Tests |
|---|---|
| Welcome, language, scaling and contrast | [App tests](../test/app_test.dart) |
| Registration and session | [Create account](../test/features/auth/create_account_page_test.dart), [sign in](../test/features/auth/sign_in_page_test.dart), [session BLoC](../test/features/auth/session_bloc_test.dart) |
| Own requests and failed reads | [Request list](../test/features/requests/requests_widget_test.dart), [request progress](../test/features/requests/request_progress_page_test.dart) |
| Single and multiple needs | [Single-need API](../test/features/requests/single_need_submission_api_test.dart), [multi-need API](../test/features/requests/multi_need_api_test.dart), [wizard](../test/features/requests/multi_need_page_test.dart) |
| Third-party requester | [Session](../test/features/auth/third_party_requester_session_test.dart), [intake API](../test/features/third_party_requester/requester_api_test.dart), [intake BLoC](../test/features/third_party_requester/requester_intake_bloc_test.dart), [pages](../test/features/third_party_requester/requester_pages_test.dart) |

The native smoke test is run separately on devices as described above. The
hosted workflow does not connect to the local API or upload artifacts.

## Local verification — 16 December 2026

The source baseline was `d7a688a` with the workflow, guide, smoke test and
evidence script modified locally. The pipeline changes were subsequently
committed as `d423123`; hosted results are linked above.

| Check | Result |
|---|---|
| Locked dependencies, formatting, analysis | Passed with Flutter 3.44.3 / Dart 3.12.2 |
| Full unit and widget suite | 138 passed |
| Android debug APK, build number 1 | Passed; 157,989,333 bytes; SHA-256 `b7999d6e810d26c52f91c32ba8367db9cc7b8e50862dbec3bf73cb2247b3cccc` |
| iOS unsigned release app, build number 1 | Passed on macOS/Xcode; executable SHA-256 `fc357345deda613bca2983deb6b217a98ee1fce14e839a71a462c1c84a9c14a9` |
| Phase 2 native API smoke | Passed on iPhone 16 Pro simulator, iOS 18.6, and HelpingHands_API36 emulator, Android 16 / API 36, against the disposable local API. Beneficiary and requester registration, sign-in, submission, progress/history and sign-out ran; requester own-list visibility was checked. |
| Physical devices and manual UI | Not verified in this run; native smoke exercises repositories, not UI gestures or assistive technology. Earlier requester UI rehearsal is recorded in [#142 verification](issue-142-contract-and-design-review.md). |
| Distribution | Android debug build uses the standard debug key; no release signing, upload, beta distribution or store release performed |

The local outputs are ignored under `mobile/build/` and can be removed during
normal build cleanup. The iOS hash identifies only the executable. Course
distribution approval and downloadable artifact retention remain unresolved.
