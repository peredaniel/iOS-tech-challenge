# CLAUDE.md

Guidance for working in this repository. See `README.md` for the rationale behind the design decisions, the 2019 ones included.

## Project

**Sing Along!** (project and targets `SingAlong`): a small iOS app, originally a technical challenge, that searches the iTunes Search API for music videos by artist, song or album. Results are grouped by artist (alphabetical list) with a horizontal rail of tracks per artist. A details screen autoplays the video preview with no controls.

## Current status (December 2026)

The code dates from 2019 and was modernized one branch at a time:
1. ✅ `documentation/claude-md`: this file.
2. ✅ `tooling/xcode-upgrade`: builds on Xcode 27.3, iOS 18 minimum, bundle ID `com.prieto-martinez.tech-challenge`, UIScene lifecycle (iOS 27 crashes without it).
3. ✅ `refactor/swiftui-migration`: UIKit/storyboards/XIBs → SwiftUI; DataSourceController and AlamofireImage dropped (`AsyncImage`).
4. ✅ `frameworks/spm-migration`: CocoaPods → Swift Package Manager.
5. ✅ `tooling/synchronized-folders`: the three target folders are Xcode synchronized folders.
6. ✅ `tooling/json5-project`: the project file is JSON5 (`project.xcproj`) instead of `project.pbxproj`.
7. ✅ `tooling/github-actions`: CI on GitHub Actions (`.github/workflows/ci.yml`), fastlane 2.243 on Ruby 3.4.
8. ✅ `tooling/coverage-reports`: CI uploads coverage to Coveralls (LCOV built from the result bundle; Slather removed).
9. ✅ `refactor/code-style`: SwiftFormat config, lint build phase in Xcode, lint step in CI.
10. ✅ `refactor/async-await`: service and repository layers are `async throws`; `SearchService` has its own tests.
11. ✅ `refactor/swift-concurrency`: Swift 6 language mode; models, service and repository are `Sendable`.
12. ✅ `testing/snapshot-tests`: snapshots re-recorded on an iPhone 18 Pro canvas, with the search bar's glass, dark mode and landscape details (the UI tests were already fixed in steps 10–11).
13. ✅ `documentation/readme`: the README describes the current app and tooling, keeps the 2019 rationale, and lists the modernization PRs.
14. ✅ `refactor/project-rename`: the app is now *Sing Along!* (`CFBundleDisplayName`, home title, launch screen), and the project, targets, folders, schemes and module are `SingAlong`, instead of "ABA Music", the name of the company that set the challenge. The repo keeps its name, `iOS-tech-challenge`.
15. ✅ Release: `develop` → `master` (PR #34).

The modernization is complete. New work follows the same branching and PR rules (see Conventions).

## Stack

- Swift 6 language mode (complete concurrency checking, data races are compile errors), SwiftUI with the `App` lifecycle, iOS 18.0 minimum. Only `LaunchScreen.storyboard` remains.
- No third-party dependencies in the app. Test dependencies come from Swift Package Manager, pinned in `SingAlong.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`:
  - Unit tests: SnapshotTesting 1.19 (`pointfreeco/swift-snapshot-testing`).
  - UI tests: Swifter 1.5 (`httpswift/swifter`, local HTTP mock server).
- Ruby 3.4 (`.ruby-version`) with Bundler 4: fastlane 2.243 is the only gem.
- Coverage goes to [Coveralls](https://coveralls.io/github/peredaniel/iOS-tech-challenge). The `coverage_report` lane turns the result bundle's line coverage (`xcrun xccov view --archive --json`) into `fastlane/test_output/lcov.info`, for the files in `SingAlong/` only (no tests or packages). Slather was dropped: it reads the project through the `xcodeproj` gem, which can't parse the JSON5 format.
- Open and build `SingAlong.xcodeproj` (there is no workspace any more).
- The project is described by `SingAlong.xcodeproj/project.xcproj`, a readable JSON5 file (converted with `xcodebuild -convert-project "Xcode Project"`). It needs Xcode 27 or later; there is no `project.pbxproj` any more. Edit it by hand like any config file: folders, targets, packages and build settings are all in one place.
- `SingAlong/`, `SingAlongTests/` and `SingAlongUITests/` are synchronized folders: every file in them belongs to its target, so adding, moving or renaming files needs no project change. The folder layout on disk is the project layout.

## Architecture

MVVM with Android Clean Architecture-style service and repository layers:
- `SingAlong/Services/`: `SearchService` (`SearchServiceType`) builds the iTunes `/search` request, fetches it with an injected `URLSession` (`session.data(from:)`) and decodes `SearchResponse`. It throws `SearchServiceError` (`invalidURL`, `invalidQueryParameters`, `unexpectedStatusCode`, `parsingError`) and passes network errors through.
- Concurrency: `Artist`, `Track` and `SearchResponse` are `Sendable` structs (equal by identifier). `SearchService` and `SearchRepository` are `final` and `Sendable`, with only immutable state, and `SearchServiceType`/`SearchRepositoryType` require `Sendable`, so the main-actor view model can await them. Everything UI-facing is `@MainActor`.
- `SingAlong/Repositories/`: `SearchRepository` (`SearchRepositoryType`) exposes `async throws` use cases (`searchMusicVideos(artist:|song:|album:)`) and maps `SearchResponse` → domain models `Artist`/`Track` (`Models/*+Mapper.swift`).
- `SingAlong/Views & view models/Screens/`: `HomeView` + `HomeViewModel` (`@Observable`, `@MainActor`), `TrackDetailsView` + `TrackDetailsViewModel`, and `TrackPlayerView` (wraps `AVPlayerViewController`: SwiftUI's `VideoPlayer` always shows controls).
- `SingAlong/Views & view models/Components/`: `SearchResultRowView`/`SearchResultRowModel` (an artist and its rail of tracks), `SearchResultCardView`/`SearchResultCardModel` (a track), `ArtworkImage` (`AsyncImage` + placeholder).
- Dependency injection: `SingAlongApp` reads `AppConfiguration_<AppEnvironment>.json` (`baseUrl`) and builds `HomeViewModel(repository:)`. `HomeViewModel.detailsViewModel(for:)` creates the next screen's view model.
- Search: setting `searchTerm` debounces 0.5 s and changing `searchScope` searches at once. Each new search cancels the one in flight (`searchTask`, which tests await). Cancelling a search also cancels its request, and a cancelled search never shows the error alert.
- Orientation: SwiftUI has no per-screen API, so screens call `OrientationController.allow(_:)` and `AppDelegate` relays the mask to UIKit.

## Build and test

```sh
# Schemes: "SingAlong" (all tests), "SingAlongTests" (unit + snapshot), "SingAlongUITests"
xcodebuild -project "SingAlong.xcodeproj" -scheme "SingAlong" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" test
```
The same through fastlane, as CI runs it (`device` and `ios_version` are optional; the default is the newest iPhone 18 Pro runtime):
```sh
bundle install
bundle exec fastlane compile_app      # build-for-testing
bundle exec fastlane full_test        # also unit_test, ui_test; results in fastlane/test_output/
bundle exec fastlane coverage_report  # LCOV from the latest full_test result bundle
```

**CI** (`.github/workflows/ci.yml`) runs `compile_app`, `full_test` and `coverage_report` on pull requests and pushes to `develop` and `master`, then uploads `lcov.info` to Coveralls (`coverallsapp/github-action`, with the default `GITHUB_TOKEN`; an upload failure doesn't fail the job). It runs on GitHub's `xcode-27` runner (free for public repos, but runners are scarce: jobs are often cancelled with "not acquired by Runner" and just need a re-run). It uses Xcode 27.3 and the iPhone 18 Pro iOS 27.3 simulator, downloading the runtime when the image lacks it: snapshots must run on the iOS version they were recorded on (iOS 27.2 draws a scope label over the home screen that 27.3 doesn't). The result bundle is uploaded as an artifact when it fails.

## Gotchas

- **UI tests** launch the app with env var `RUNNING_UI_TESTS=1`, which switches to `AppConfiguration_uiTests.json` (`http://localhost:8080/`). `MockServer` (built on Swifter, in `SingAlongUITests/MockServer/`) serves the stubs from `SingAlongUITests/Source/Server responses/`. `Info.plist` has an ATS exception for `localhost`.
- UI tests find elements by the search field placeholder `"Type in to search..."`, the scope segments `Artist`/`Song`/`Album`, artist names (static texts), track cards (buttons labelled with the track name), details texts (`"Country: USA"`, `"Genre: Rock"`) and the accessibility identifiers `emptyResponseLabel` and `welcomeLabel`. Keep these stable across UI changes.
- SwiftUI `List` shows up in UI tests as `collectionViews`, not `tables`. To check that an element was scrolled away, use `isOnScreen` (`BaseUITestCase.swift`): `isHittable` fails on off-screen elements.
- XCUITest's API is isolated to the main actor in the iOS 27 SDK: `BaseUITestCase` is `@MainActor` and overrides the `async` `setUp`/`tearDown` (XCTest's synchronous ones are nonisolated, and a `@MainActor` override of them doesn't compile). A failure in an `async` `setUp`/`tearDown` while `continueAfterFailure` is `false` hangs XCTest until the CI job times out, so `BaseUITestCase` only turns it off at the end of `setUp` and back on at the start of `tearDown`. Do the same in new test cases that touch main-actor APIs.
- `SearchServiceTests` stub the network with `MockURLProtocol` (`SingAlongTests/Mocks/`): pass `MockURLProtocol.session()` to `SearchService`, set `requestHandler` (a `@Sendable` closure, so use static helpers rather than capturing the test case) and check `requests`. Its state and `MockSearchRepository`'s recorded searches are guarded by a `Mutex` (Synchronization). Repository and view model tests use `MockSearchService` (JSON files in `SingAlongTests/Resources/`) and `MockSearchRepository` instead.
- **Snapshot tests** host SwiftUI views through `assertScreenSnapshot`/`assertComponentSnapshot` (`SingAlongTests/Mocks/SnapshotHelpers.swift`, `@MainActor`), on the iPhone 18 Pro iOS 27.3 simulator. Screens are drawn on `ViewImageConfig.iPhone18Pro(_:style:)` (402×874 pt @3x, sRGB), declared there because SnapshotTesting's newest device is the iPhone 13 Pro Max; both helpers take a `style` (light/dark), and screens an `orientation`. Reference images are in `SingAlongTests/Source/Views tests/__Snapshots__/`. To re-record, delete the images and run the tests twice, then run them a few more times in separate launches to catch flakiness.
- Off-screen snapshots don't render materials, so the home screen (search bar glass) passes `inKeyWindow: true`: it renders in the test host's window, with the window's appearance matched and UIKit animations off (or the glass is captured mid-animation), and tolerates 0.01% differing pixels (anti-aliasing noise). Don't use it for screens with endless animations: the details screen's loading spinner never matches. The scope bar never shows: it appears only while the search field is focused.
- The `Info.plist` files and the snapshot reference images are excluded from their targets by the `membership-exceptions` in `project.xcproj`. Xcode ignores folder paths there, so each image is listed by itself: add new ones to the `SingAlongTests` exclusions, or they get copied into the test bundle (harmless, but untidy).
- `ENABLE_USER_SCRIPT_SANDBOXING` is `NO`: a sandboxed script can't read the subfolders of a synchronized folder, which the SwiftFormat phase needs. Keep that in mind before adding other script phases.
- `xcode-select` may point at the Command Line Tools. Prefix `xcodebuild` with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` if it complains.
- The README spec is the source of truth for behavior: home is portrait-only, details can rotate. The search bar is always visible and focused on appear. Search is debounced 0.5 s. Errors show an alert; empty results show an inline message.

## Conventions

- **Code style**: Ray Wenderlich Swift style guide, but with **4-space indentation**, enforced by SwiftFormat 0.64 (`brew install swiftformat`) with `.swiftformat` at the repo root:
  - Fix: run `swiftformat .` from the repo root before committing. Check only: `swiftformat --lint .`
  - Every target has a "SwiftFormat" build phase that lints its folder and shows violations as Xcode warnings. It never rewrites files, and it skips with a warning if SwiftFormat isn't installed.
  - CI runs `swiftformat --lint` first and fails on any violation, with annotations on the PR.
  - Disabled rules: `numberFormatting` (iTunes IDs aren't quantities) and `noForceUnwrapInTests` (it changes test behavior).
- **Branching**: a GitFlow variant with one branch per *task*, named by topic: `documentation/`, `feature/`, `frameworks/`, `refactor/`, `reskin/`, `testing/`, `tooling/`.
- Every branch merges into `develop` through a pull request, and tests must pass first. `develop` → `master` happens through a release PR. Keep old branches (they are part of the challenge history).
