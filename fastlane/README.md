fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios unit_test

```sh
[bundle exec] fastlane ios unit_test
```

Runs the app's unit and snapshot tests.

Usage example: fastlane unit_test device:'iPhone 18 Pro' ios_version:'27.3' (both optional)

### ios ui_test

```sh
[bundle exec] fastlane ios ui_test
```

Runs the app's UI tests.

Usage example: fastlane ui_test device:'iPhone 18 Pro' ios_version:'27.3' (both optional)

### ios full_test

```sh
[bundle exec] fastlane ios full_test
```

Runs the app's full test suite.

Usage example: fastlane full_test device:'iPhone 18 Pro' ios_version:'27.3' (both optional)

### ios coverage_report

```sh
[bundle exec] fastlane ios coverage_report
```

Converts the coverage of the latest test run into an LCOV file for the app's sources.

Run it after full_test (or unit_test, ui_test). Writes fastlane/test_output/lcov.info.

Usage example: fastlane coverage_report result_bundle:'fastlane/test_output/SingAlong.xcresult' (optional)

### ios compile_app

```sh
[bundle exec] fastlane ios compile_app
```

Builds the app and its test targets for the simulator.

This lane makes sure that everything compiles before running any test, thus catching compilation errors early.

Usage example: fastlane compile_app device:'iPhone 18 Pro' ios_version:'27.3' (both optional)

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
