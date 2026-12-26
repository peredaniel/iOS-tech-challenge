# iOS Tech Challenge

[![CI](https://github.com/peredaniel/iOS-tech-challenge/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/peredaniel/iOS-tech-challenge/actions/workflows/ci.yml)
[![Coverage Status](https://coveralls.io/repos/github/peredaniel/iOS-tech-challenge/badge.svg?branch=master)](https://coveralls.io/github/peredaniel/iOS-tech-challenge)
[![iOS 18.0+](https://img.shields.io/badge/iOS-18.0+-green.svg)](https://developer.apple.com/ios/)
[![Swift 6](https://img.shields.io/badge/Swift-6-orange.svg)](https://www.swift.org)

In this manuscript we explain and discuss the changes that have been implemented, along with some additional tools that have been added to the project or the repository.

This challenge was originally solved in 2019, with UIKit, storyboards and CocoaPods. In December 2026 we brought it up to date: the app is now written in SwiftUI with Swift 6 and async/await, and its tooling runs on Xcode 27. The app has a new name too: it is now called *Sing Along!*, instead of the name of the company that set the challenge. The sections below describe the app as it is today, and keep the reasoning behind the original decisions where it still applies. The [Modernization](#modernization-2026) section lists every step of the update.

## Table of contents

- [iOS Tech Challenge](#ios-tech-challenge)
  * [Table of contents](#table-of-contents)
  * [Getting started](#getting-started)
  * [Code refactor](#code-refactor)
    + [Code styling](#code-styling)
    + [Architecture and design pattern](#architecture-and-design-pattern)
      - [Service and repository layers](#service-and-repository-layers)
      - [Model-View-ViewModel architecture](#model-view-viewmodel-architecture)
      - [Concurrency](#concurrency)
    + [User interface](#user-interface)
    + [Dependency injection](#dependency-injection)
  * [Feature implementation](#feature-implementation)
    + [Deployment target and dark mode](#deployment-target-and-dark-mode)
  * [Tests](#tests)
    + [Unit tests](#unit-tests)
    + [Snapshot tests](#snapshot-tests)
    + [UI tests](#ui-tests)
      - [MockServer](#mockserver)
  * [Third-party frameworks](#third-party-frameworks)
    + [SnapshotTesting](#snapshottesting)
    + [Swifter](#swifter)
    + [Removed frameworks](#removed-frameworks)
  * [Tools](#tools)
    + [Continuous Integration](#continuous-integration)
    + [Code coverage reports](#code-coverage-reports)
    + [Project file](#project-file)
  * [Branching strategy](#branching-strategy)
  * [Modernization (2026)](#modernization-2026)

## Getting started

You need Xcode 27 or later: the project file uses the JSON5 format introduced in Xcode 27 (see [Project file](#project-file) below). Open `SingAlong.xcodeproj` and press `Run`. Xcode resolves the test dependencies through Swift Package Manager; the app itself has none.

To run every test from the command line:

```sh
xcodebuild -project "SingAlong.xcodeproj" -scheme "SingAlong" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" test
```

Or through [fastlane](https://fastlane.tools), as the CI does (Ruby 3.4 and Bundler):

```sh
bundle install
bundle exec fastlane full_test        # or unit_test, ui_test
bundle exec fastlane coverage_report  # LCOV file from the last test run
```

The snapshot tests are recorded on the iPhone 18 Pro simulator with iOS 27.3, and only pass there (see [Snapshot tests](#snapshot-tests) below).

## Code refactor

As a first step prior to the implementation of the requested feature we analyzed the code provided to create a list of tasks to be performed. The code analysis proved that a huge code refactor was necessary before being able to use good practices and clean code architectures during the feature implementation. In the following we detail which particular tasks were performed as part of the code refactor.

### Code styling

The original code base lacked of a homogeneous code style. Therefore, our first step in the refactor consisted in choosing a code style guide to use, and then refactor the code to conform to it. Since it's already a standard used by most developers, we chose the Swift code style guide from Ray Wenderlich which can be found [here](https://github.com/kodecocodes/swift-style-guide), with a minor exception in the [Spacing](https://github.com/kodecocodes/swift-style-guide#spacing) section: we use **4 spaces** instead of 2 to indent.

In 2019 we ran [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) by hand at least once a day. The style is now enforced: the rules live in `.swiftformat` at the root of the repository, and
* Every target has a build phase that lints its sources and shows any violation as an Xcode warning. It never rewrites files, and it is skipped (with a warning) when SwiftFormat isn't installed.
* The CI runs `swiftformat --lint` before building and fails on any violation, annotating the pull request.
* Running `swiftformat .` from the root of the repository fixes every violation.

### Architecture and design pattern

Next step in our refactor consisted in adding some architecture. The original code base used a standard MVC design pattern, with just two view controllers which handled all the view interaction, business logic and backend calls. This made really difficult to understand what was going on, so we wanted to use some modern design pattern to split responsabilities and concerns. We finally decided to use **Model-View-ViewModel** architecture, adding the repositories with use cases and service layers from Android Clean Architecture.

#### Service and repository layers

Our first goal consisted in removing the backend calls from the view controllers and create a devoted layer for them. For this, we created two layers:
* Service layer: `SearchService` builds the request to the iTunes Search API, performs it with an injected `URLSession` and decodes the response. It returns the fetched data or throws a `SearchServiceError` (invalid URL or query, unexpected status code, parsing error); network errors are passed through.
* Repository layer: `SearchRepository` contains the use cases of the functions implemented in the service layer (`searchMusicVideos(artist:)`, `searchMusicVideos(song:)` and `searchMusicVideos(album:)`), calls them and converts the model objects returned by the service into *domain* model objects.

In addition, we implemented a new model object, `SearchResponse`, which is the model returned from the service. The previously implemented model objects, `Artist` and `Track`, were converted into domain model objects to which the `SearchResponse` is mapped.

Both layers are described by protocols (`SearchServiceType` and `SearchRepositoryType`), so that tests can replace them with mocks. Every call is an `async throws` function, so the usage of network calls is summarized as follows:

1. A use case implemented in a repository is awaited somewhere in the code (we don't care by who).
2. The repository awaits the corresponding service function with the necessary parameters to execute the backend call.
3. The service creates the request and performs it.
4. The service either returns the downloaded data, parsed into a model object, or throws an error.
5. The repository converts the returned model object into domain model objects and returns them to whoever invoked the use case. Errors are thrown back to the caller.

In 2019 these steps used completion blocks; they became `async` functions during the [modernization](#modernization-2026), which made the error handling much shorter.

#### Model-View-ViewModel architecture

Our next step after implementing the service and repository layers consisted in adopting a MVVM design pattern and refactor the code accordingly. This task included the implementation of a view model for every screen and component of the app, and moving any logic not directly related to view creation, view refresh or user interaction handling to the view model. The app now contains the following pairs:
* `HomeView` and `HomeViewModel`: the search screen.
* `TrackDetailsView` and `TrackDetailsViewModel`: the details of a track, with the video preview.
* `TrackPlayerView` and `TrackPlayerViewModel`: the video player.
* `SearchResultRowView` and `SearchResultRowModel`: an artist with the rail of their tracks.
* `SearchResultCardView` and `SearchResultCardModel`: a track in the rail.

The views notify their view models of any user interaction, and the view models perform the corresponding actions. In 2019 the view models asked the views to refresh through delegates, which needed several new delegate protocols for the two-way communication. Now `HomeViewModel` is `@Observable` (the [Observation](https://developer.apple.com/documentation/observation) framework), and SwiftUI refreshes the views whenever a property they read changes, with no extra code.

#### Concurrency

In 2019 we gave a deep thought on whether to use reactive programming (mainly [ReactiveCocoa](https://github.com/ReactiveCocoa/ReactiveCocoa) or [RxSwift](https://github.com/ReactiveX/RxSwift)) and finally decided against it: they are **huge** dependencies, this tiny app would not benefit much from them, and completion blocks and delegates already covered our needs. [Combine](https://developer.apple.com/documentation/combine/) had been released only a few months before.

Swift has since solved this problem natively, so the app needs no reactive framework at all:
* The service and repository layers are `async throws`.
* Typing in the search bar starts a search after a 0.5 seconds debounce, run by a `Task` that sleeps first. Each new search cancels the one in flight, and cancelling a search also cancels its network request.
* The project compiles in the **Swift 6** language mode, where data races are compile errors. The model objects, the service and the repository are `Sendable`, and everything related to the user interface runs on the main actor.

### User interface

The whole user interface is written in **SwiftUI**, and navigation is driven by a `NavigationStack` in `HomeView`. Only the launch screen is still a storyboard. The video player wraps `AVPlayerViewController`, since SwiftUI's `VideoPlayer` always shows the playback controls and the specification asks for none.

In 2019 we used storyboards and XIB files, with segues in `Search.storyboard` to give a clear picture of the flow of the app, because almost every project we took part in that year used them. SwiftUI keeps the views just as short, without the separate files.

### Dependency injection

Dependency injection is performed at the view model layer. That is, any dependency necessary for a view model is injected during initialization: `SingAlongApp` reads the configuration of the current environment (the base URL), builds the repository and injects it into `HomeViewModel`, and `HomeViewModel` creates the view model of the details screen. Swapping the configuration is how the UI tests point the app at a local mock server (see [UI tests](#ui-tests) below).

## Feature implementation

As part of this assignment we have been required to implement a new feature. The requirements, as specified in the originally included *README.md* file, read as follows:
> * Users would be able to search content by artist name and enjoy it while singing.
> * Results should be presented in a modern fashion way.
> * Usability is a most for us and we would like to have a fresh user experience.

With these requirements in mind, we outlined the specifications for our task development:
* Home screen must not rotate (only portrait mode is available).
* Search must be performed in the home screen using the native search bar of the platform (`UISearchBar` in 2019, SwiftUI's `searchable` modifier today).
* Search bar must always be visible, not hiding under any circumstance.
* Search bar must be the focus when the app first starts (that is, the keyboard is deployed and the user may type in directly) and whenever the screen loads (even from a "back" navigation).
* Search must have three scopes: *artist* (by requirement), *album* and *song*. These scopes must be presented as part of the search bar using the native API of the search bar.
* Search results must be updated automatically as the user types in into the search bar or changes the search scope. A delay of 0.5 seconds must be respected between the last key stroke and the search execution to avoid performing unnecessary calls to the backend.
* Search results (tracks) must be grouped by artist, and artists must be displayed in *alphabetical* order in a list.
* Tracks belonging to the same artist must be presented as a *horizontal rail*.
* In case of error, an alert must be displayed to inform the user. A single button to close the alert must be included.
* In case of a result not returning any result, the user must be informed without disturbing normal app usage (so, no alerts).
* Details screen must play the video music preview automatically and stop when it ends. No controls must be displayed in the player.
* Details screen must enable rotation to landscape.

These requirements lead to the original implementation and design, which we show in the following GIF (recorded in 2019, before the move to SwiftUI and the new name):

<img src="Tour.gif" width="300">

### Deployment target and dark mode

In 2019 we raised the deployment target to iOS 13.0, since iOS 13 included a lot of API changes, mainly due to the addition of *dark mode*, and it was simpler to raise it than to handle every non-compatible API. The deployment target is now **iOS 18.0**, which comes with every SwiftUI and Observation API the app uses.

The app supports dark mode, and the snapshot tests check both appearances. Don't hesitate on giving it a try by turning on dark mode in the simulator (*Features* > *Toggle Appearance* in the Simulator app).

## Tests

Although both the unit tests and the UI tests target were already included in the original code base, there were no tests implemented besides the default empty tests that are created when the test bundles are added to a Xcode project. We extensively expanded both testing targets to raise code coverage to nearly 100% and cover several user journeys when using this section of the app.

### Unit tests

Unit tests are tests of isolated components or business logic using mock objects. Therefore, as a general basis, at the very least every view model should include unit tests when using the MVVM architecture. Furthermore, when using repositories in Android Clean Architecture, all of the repositories should include unit tests too. Therefore we have implemented unit tests for the following components:
* Mappers from server model object `SearchResponse` to domain model objects `Artist` and `Track`.
* Service `SearchService`, with the network stubbed by a `URLProtocol` subclass (`MockURLProtocol`), so that we can check the requests it builds and how it handles every response.
* Repository `SearchRepository`.
* View models `HomeViewModel`, `SearchResultCardModel`, `SearchResultRowModel`, `TrackDetailsViewModel` and `TrackPlayerViewModel`.

As usual, all of these tests use mock objects to pass data or record calls and perform validations. The tests of `HomeViewModel` await the search task, instead of waiting a fixed time for the debounce and the response.

### Snapshot tests

By means of the framework **SnapshotTesting** (see [the corresponding section](#snapshottesting) below) we included snapshot tests of every view in the app, from the simplest card to a whole screen. In particular, we implemented snapshot tests for the following views:
* `HomeView`: initial state, search results (in light and dark mode) and empty results.
* `TrackDetailsView`: with and without artwork or preview, with long texts, in light and dark mode, and in landscape.
* `SearchResultRowView`
* `SearchResultCardView`

The only view without snapshot tests is the `TrackPlayerView`, since it is a straightforward wrapper of `AVPlayerViewController` and we considered it unnecessary: its usage is already covered by the UI tests.

Screens are drawn on an iPhone 18 Pro canvas, and the home screen is drawn in a real window so that the translucent material of the search bar shows. Rendering changes slightly between iOS versions, so the reference images only match on the simulator they were recorded on (iPhone 18 Pro, iOS 27.3), which the CI installs too.

Snapshots can be found in `SingAlongTests/Source/Views tests/__Snapshots__/`.

### UI tests

Contrary to unit tests, UITests run the app and perform an already implemented set actions from the point of view of a user. Therefore, there is no access to the code: we can only access to what is on screen. Bearing this in mind, we used UITests to test user journeys in several use cases. In particular, we grouped the UITests as follows:
* **ApplicationUITests**: These are general tests with a non-specific scope. In this case, there is a single UITest to run the app until we reach the home screen. This is to make sure that the app normal initialization process does not break when introducing changes.
* **NavigationUITests**: These are tests devoted to navigation between different screens. No feature is tested in these tests unless it is necessary to trigger the navigation. In this case, we implemented the navigation from the home screen to the track details screen and back to the home screen in all three search scopes: artist, song and album. They also include device rotation while in the track details screen.
* **SearchUITests**: These are the particular UITests for the search feature. They include several scenarios, including:
  - Perform a search and obtain an error. Then perform a search again and obtain a successful response (in all three search scopes).
  - Perform a search and obtain a successful *empty* response (in all three search scopes).
  - Perform a search and obtain a successful *non-empty* response (in all three search scopes).
  - Perform a search and obtain a successful *non-empty* response. Then change scope and obtain a new successful *non-empty* response without changing search term (in all possible combinations: artist -> song, artist -> album, song -> artist, song -> album, album -> artist and album -> song).
  - Perform a search and obtain a successful *non-empty* response. Then perform a new search and obtain a new successful *non-empty* response (in all three search scopes).

Of course, there are more scenarios to take into account, but most of them will be combinations of the above. The same tests that covered the UIKit app in 2019 cover the SwiftUI app today: they find elements by what the user sees (texts, placeholders, buttons), so they survived the rewrite with only minor changes.

#### MockServer

Using [Swifter](#swifter)'s `HttpServer` class as a basis we implemented a `MockServer` class which enables us to register JSON responses to a specific endpoint and get those responses when the app performs a "remote" call to that endpoint. This enables us to remove the unknown component of remote calls from UITests. Furthermore, the endpoint response may be modified at runtime, and therefore this class behaves as a real server running in our localhost.

In our implementation we added some helper functions and structs to easily register responses and log a detailed warning message in the debugger when a response is missing from the mock server. Note that you may not need to register every response to the mock server if your tests aren't using it, and thus a missing response does not stop the test execution unless the user journey is blocked by the missing data. The complete implementation may be found in the files `MockServer.swift` and `HttpStubInfo.swift` within the `SingAlongUITests/MockServer` folder.

The only catch to use this `MockServer` class (and, in general, the `HttpServer` from Swifter) is that we must set our app to perform calls only to `http://localhost` (to any port we specify). Therefore, there are several points to take into account:
* We must open our app to use a non-secure connection in our localhost (since it's `http` and not `https`). The `Info.plist` has an App Transport Security exception for `localhost` only.
* We must implement some way to change the base url of our remote calls to `http://localhost` **only** when running UITests. The UI tests launch the app with the environment variable `RUNNING_UI_TESTS=1`, which makes it read `AppConfiguration_uiTests.json` instead of the default configuration.

## Third-party frameworks

Since the frameworks were not included in the original repository, one of the first things we did in 2019 was a `pod install --repo-update` to install the dependencies. After that, we reviewed all the dependencies included in the `Podfile` and their usage in the code, and removed all of them except for `AlamofireImage`, which was the only one under use.

Today the **app has no third-party dependencies**, and the test targets use two, which are fetched by [Swift Package Manager](https://www.swift.org/documentation/package-manager/) and pinned in `Package.resolved`. CocoaPods and the checked-in `Pods/` folder are gone.

### SnapshotTesting

`SnapshotTesting` is a library similar to [iOSSnapshotTestCase](https://github.com/uber/ios-snapshot-test-case) (formerly maintained by Facebook, now maintained by Uber) developed by the awesome team of Point-Free. Contrary to `iOSSnapshotTestCase`, `SnapshotTesting` is written purely in Swift and is compatible with [Nimble](https://github.com/Quick/Nimble) using a plugin.

This library enables us to snapshot test views, server responses and more in several formats, from images to plain text files, which makes it outstandingly versatile. It snapshots SwiftUI views as easily as UIKit ones.

**Source:** [https://github.com/pointfreeco/swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing)

### Swifter

`Swifter` is a library providing a tiny http server engine written in Swift. Documentation is short at the very best in their GitHub, but the repository does include several examples and use cases which are really helpful. This is the base for the [MockServer](#mockserver) class introduced previously.

**Source:** [https://github.com/httpswift/swifter](https://github.com/httpswift/swifter)

### Removed frameworks

The 2019 app used two more frameworks, which the move to SwiftUI made unnecessary:
* [AlamofireImage](https://github.com/Alamofire/AlamofireImage) downloaded and cached the artwork images. SwiftUI's `AsyncImage` does the job now.
* [DataSourceController](https://github.com/peredaniel/DataSourceController/), an open source library developed and maintained by myself, implemented `UITableViewDataSource` and `UICollectionViewDataSource` with a declarative API of sections, removing a lot of boilerplate code. SwiftUI's `List` and `ForEach` are declarative already.

## Tools

In addition to the feature implementation, the code refactor and the tests implementation, we added several tools to the repository which help us keep it healthy.

### Continuous Integration

Since this repository is *public* (since it's forked from a *public* repository), we use a Continuous Integration server to run the tests and perform additional tasks automatically. In combination with our [Branching strategy](#branching-strategy) and some protection rules on `master` and `develop`, we ensure that no code is ever merged to these branches without passing the proper tests.

In 2019 this was a Travis CI instance. It is now a [GitHub Actions workflow](.github/workflows/ci.yml), which runs on every pull request to `master` or `develop` and on every push to either branch. Its single job runs the following steps on a macOS runner with Xcode 27.3:
- **Check code style**: Runs `swiftformat --lint`. Any violation fails the job before anything is built.
- **Compile**: Builds the app and the test targets (`fastlane compile_app`), so that compilation errors stop the job early.
- **Run tests**: Runs the unit, snapshot and UI tests (`fastlane full_test`) on the iPhone 18 Pro simulator with iOS 27.3, which the job downloads when the runner doesn't have it.
- **Gather code coverage data**: Turns the coverage of the test run into an LCOV file (`fastlane coverage_report`) and uploads it to Coveralls (see [Code coverage reports](#code-coverage-reports) below).

When the tests fail, the job uploads the test results, so that the failures (and the differing snapshots) can be inspected in Xcode. You may take a look at all the runs by following this link:

[https://github.com/peredaniel/iOS-tech-challenge/actions](https://github.com/peredaniel/iOS-tech-challenge/actions)

### Code coverage reports

Since this repository is *public* (since it's forked from a *public* repository), we created a Coveralls instance attached to it to gather code coverage data and display it as a report. This code coverage data is generated automatically by Xcode when running tests.

In 2019 the data was gathered and uploaded using [Slather](https://github.com/SlatherOrg/slather). Slather can't read the new project file format, so the `coverage_report` lane now reads the coverage with Xcode's own `xccov` tool and writes an LCOV file with the app's sources only (no tests or packages), which the CI uploads to Coveralls.

You may take a look at the code coverage reports for `master` in Coveralls by following this link:

[https://coveralls.io/github/peredaniel/iOS-tech-challenge](https://coveralls.io/github/peredaniel/iOS-tech-challenge)

### Project file

The project is described by `SingAlong.xcodeproj/project.xcproj`, a readable JSON5 file introduced in Xcode 27, instead of the classic `project.pbxproj`. In addition, the folders of the three targets (`SingAlong`, `SingAlongTests` and `SingAlongUITests`) are *synchronized folders*: every file inside them belongs to its target, so adding, moving or renaming files needs no change in the project file. Together, these make the project file short and easy to review, and put an end to merge conflicts in it.

## Branching strategy

In order to illustrate our usage of good practices in Git, we used a variant of [GitFlow](https://datasift.github.io/gitflow/IntroducingGitFlow.html) during this assignment. In pure GitFlow, a feature is implemented in a single branch named `feature/name-of-feature`. In our case we had a single feature to implement, and therefore made not much sense, so we made a branch for every *task* instead of every *feature*. These tasks have been grouped in folders by topics, which include:
* Documentation: Writing this README file and the `CLAUDE.md` file.
* Feature: Implementation of the requested feature.
* Frameworks: Clean-up of dependencies and fixing linking errors, and the migration to Swift Package Manager.
* Refactor: Code styling, migration to MVVM architecture, service and repository layers, migration to storyboards and XIB files (and later to SwiftUI), async/await and Swift 6, and a final clean-up of the code.
* Re-skin: Anything related to view changes, mainly in the storyboards and XIB files.
* Testing: Implementation of unit, snapshot and UI tests, improvement of code coverage.
* Tooling: CI setup, code coverage reports, Xcode upgrades and the project file.

Although I usually delete my active branches once they have been merged, I kept them for this assignment so that anyone may take a look:
[https://github.com/peredaniel/iOS-tech-challenge/branches/all](https://github.com/peredaniel/iOS-tech-challenge/branches/all)

In addition, altough it was not required (and not necessary, since I was the only developer), I always merged my changes using pull requests, which in turn triggered builds in the CI that prevented me from merging any breaking changes. You may find the list of merged pull requests in the following link:

[https://github.com/peredaniel/iOS-tech-challenge/pulls?q=is%3Apr+is%3Aclosed](https://github.com/peredaniel/iOS-tech-challenge/pulls?q=is%3Apr+is%3Aclosed)

## Modernization (2026)

Seven years after the original solution, we updated the app and its tooling to current standards, following the same branching strategy: one task per branch, each merged into `develop` through a pull request once the CI passed. The tasks were the following:

| Pull request | Branch | Changes |
| --- | --- | --- |
| [#20](https://github.com/peredaniel/iOS-tech-challenge/pull/20) | `documentation/claude-md` | A `CLAUDE.md` file with guidance for AI coding agents working in the repository. |
| [#21](https://github.com/peredaniel/iOS-tech-challenge/pull/21) | `tooling/xcode-upgrade` | Builds on Xcode 27 with iOS 18 as the deployment target, and moves to the scene life cycle (which iOS 27 requires). |
| [#22](https://github.com/peredaniel/iOS-tech-challenge/pull/22) | `refactor/swiftui-migration` | Rewrites the user interface in SwiftUI, dropping the storyboards, the XIB files, DataSourceController and AlamofireImage. |
| [#23](https://github.com/peredaniel/iOS-tech-challenge/pull/23) | `frameworks/spm-migration` | Replaces CocoaPods with Swift Package Manager. |
| [#24](https://github.com/peredaniel/iOS-tech-challenge/pull/24) | `tooling/synchronized-folders` | Turns the folders of the three targets into synchronized folders. |
| [#25](https://github.com/peredaniel/iOS-tech-challenge/pull/25) | `tooling/json5-project` | Converts the project file to the JSON5 format. |
| [#26](https://github.com/peredaniel/iOS-tech-challenge/pull/26) | `tooling/github-actions` | Moves the CI from Travis CI to GitHub Actions, with an up-to-date fastlane. |
| [#27](https://github.com/peredaniel/iOS-tech-challenge/pull/27) | `tooling/coverage-reports` | Uploads coverage to Coveralls from an LCOV file built with `xccov`, replacing Slather. |
| [#28](https://github.com/peredaniel/iOS-tech-challenge/pull/28) | `refactor/code-style` | Enforces the code style with SwiftFormat, in Xcode and in the CI. |
| [#29](https://github.com/peredaniel/iOS-tech-challenge/pull/29) | `refactor/async-await` | Moves the service and repository layers to async/await, and adds tests for the service. |
| [#30](https://github.com/peredaniel/iOS-tech-challenge/pull/30) | `refactor/swift-concurrency` | Adopts the Swift 6 language mode, with complete concurrency checking. |
| [#31](https://github.com/peredaniel/iOS-tech-challenge/pull/31) | `testing/snapshot-tests` | Records the snapshots on an iPhone 18 Pro canvas, adding dark mode and landscape. |
| [#32](https://github.com/peredaniel/iOS-tech-challenge/pull/32) | `documentation/readme` | Updates this README. |
| [#33](https://github.com/peredaniel/iOS-tech-challenge/pull/33) | `refactor/project-rename` | Renames the app to *Sing Along!*, and the project, targets and schemes to `SingAlong`. |

The modernization was carried out with the help of [Claude Code](https://claude.com/claude-code), an AI coding agent, which is why the repository includes a `CLAUDE.md` file: it describes the project, the commands to build and test it, and the pitfalls we found along the way.
