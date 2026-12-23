# CLAUDE.md

Guidance for working in this repository. See `README.md` for the full rationale behind the original design decisions.

## Project

**ABA Music**: a small iOS app, originally a technical challenge, that searches the iTunes Search API for music videos by artist, song or album. Results are grouped by artist (alphabetical list) with a horizontal rail of tracks per artist. A details screen autoplays the video preview with no controls.

## Current status (December 2026)

The code dates from 2019 and **does not build with the current toolchain (Xcode 27.3)**:
the app and Pods targets set iOS 13.0 / 8.0 / 9.0 as their minimum, and the supported range is now 15.0–27.3.

A modernization is in progress, one branch at a time. In order:
1. `documentation/claude-md`: this file.
2. `tooling/xcode-upgrade`: iOS 18 minimum, recommended settings, `@main`, bundle ID `com.prieto-martinez.tech-challenge`.
3. `refactor/swiftui-migration`: UIKit/storyboards/XIBs → SwiftUI; drop DataSourceController and AlamofireImage (use `AsyncImage`).
4. `frameworks/spm-migration`: CocoaPods → Swift Package Manager.
5. `tooling/synchronized-folders`: Xcode synchronized folders.
6. `tooling/json5-project`: `xcodebuild -convert-project "Xcode Project"` (JSON5 `project.xcproj`).
7. `tooling/github-actions`: replace Travis CI.
8. `tooling/coverage-reports`: Coveralls from GitHub Actions.
9. `refactor/code-style`: `.swiftformat` config + CI lint.
10. `refactor/async-await`: service/repository layers to async/await.
11. `refactor/swift-concurrency`: Sendable models, Swift 6 language mode.
12. `testing/snapshot-tests`: re-record snapshots, fix UI tests.
13. `documentation/readme`: update the README.

Update this section as branches are merged.

## Stack (as of this branch)

- Swift 5.0, UIKit, storyboards (`Search.storyboard`, `LaunchScreen.storyboard`) and XIB cells, iOS 13.0 minimum.
- CocoaPods 1.8.3. `Pods/` **is checked into the repo**. `pod` is not installed locally, so do not expect `pod install` to work.
  - App: AlamofireImage 3.5 (+ Alamofire 4.8), DataSourceController 1.0 (the repo owner's own library, no longer maintained).
  - Unit tests: SnapshotTesting 1.6. UI tests: Swifter 1.4.7 (local HTTP mock server).
- Ruby tooling via Bundler 1.17: fastlane 2.133, slather 2.4. CI on Travis (`.travis.yml`) is dead; coverage went to Coveralls (`.slather.yml`).
- Always open/build `ABA Music.xcworkspace` (until the SPM migration).

## Architecture

MVVM with Android Clean Architecture-style service and repository layers:
- `ABA Music/Services/`: `SearchService` (`SearchServiceType`) builds the iTunes `/search` request with `URLSession` and decodes `SearchResponse`.
- `ABA Music/Repositories/`: `SearchRepository` (`SearchRepositoryType`) exposes use cases (`searchMusicVideos(artist:|song:|album:)`) and maps `SearchResponse` → domain models `Artist`/`Track` (`Models/*+Mapper.swift`).
- `ABA Music/Views & view models/`: view controllers (`Home`, `Track details`, `Track player`) and their view models, plus cell view models driven by DataSourceController.
- Dependency injection: `AppDelegate` reads `AppConfiguration_<environment>.json` (`baseUrl`) and injects `HomeViewModel(repository:)` into the root `HomeViewController`. Each view model creates the next screen's view model.
- View models talk to views through delegate protocols; async work uses completion handlers.

## Build and test

```sh
# Schemes: "ABA Music" (all tests), "ABA MusicTests" (unit + snapshot), "ABA MusicUITests"
xcodebuild -workspace "ABA Music.xcworkspace" -scheme "ABA Music" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" test
```
The fastlane lanes (`compile_app`, `unit_test`, `ui_test`, `full_test` in `fastlane/Fastfile`) pin an SDK version and are outdated.

## Gotchas

- **UI tests** launch the app with env var `RUNNING_UI_TESTS=1`, which switches to `AppConfiguration_uiTests.json` (`http://localhost:8080/`). `MockServer` (built on Swifter, in `ABA MusicUITests/MockServer/`) serves the stubs from `ABA MusicUITests/Source/Server responses/`. `Info.plist` has an ATS exception for `localhost`.
- UI tests find elements by the search field placeholder `"Type in to search..."`, the scope segments `Artist`/`Song`/`Album`, static texts (artist names, `"Country: USA"`, `"Genre: Rock"`) and the accessibility identifiers `emptyResponseLabel` and `welcomeLabel`. Keep these stable across UI changes.
- **Snapshot tests** depend on the device and OS. Reference images are in `ABA MusicTests/Source/Views tests/__Snapshots__/` and must be re-recorded when the simulator or UI changes.
- The README spec is the source of truth for behavior: home is portrait-only, details can rotate. The search bar is always visible and focused on appear. Search is debounced 0.5 s. Errors show an alert; empty results show an inline message.

## Conventions

- **Code style**: Ray Wenderlich Swift style guide, but with **4-space indentation**; formatted with SwiftFormat.
- **Branching**: a GitFlow variant with one branch per *task*, named by topic: `documentation/`, `feature/`, `frameworks/`, `refactor/`, `reskin/`, `testing/`, `tooling/`.
- Every branch merges into `develop` through a pull request, and tests must pass first. `develop` → `master` happens through a release PR. Keep old branches (they are part of the challenge history).
