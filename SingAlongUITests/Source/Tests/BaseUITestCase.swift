import XCTest

/// XCUITest's API is isolated to the main actor, so the UI tests are too.
@MainActor
class BaseUITestCase: XCTestCase {
    let mockServer = MockServer()
    let application = XCUIApplication()
    var isRealDevice: Bool {
        ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] == nil
    }

    override func setUp() async throws {
        try await super.setUp()
        mockServer.setUp()
        launchApp()
        // A failure in an async setUp or tearDown hangs XCTest when it can't continue after
        // failures, so stop at the first failure only within the test itself.
        continueAfterFailure = false
    }

    func launchApp() {
        application.launchEnvironment["RUNNING_UI_TESTS"] = "1"
        // Pin the language and region, so texts and dates don't depend on the simulator's settings.
        application.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        application.launch()
    }

    func relaunchApp() {
        application.terminate()
        application.activate()
    }

    override func tearDown() async throws {
        continueAfterFailure = true
        print(XCUIApplication.debugDescription())
        mockServer.tearDown()
        application.terminate()
        try await super.tearDown()
    }
}

extension XCUIElement {
    func clearText() {
        guard let stringValue = value as? String, !stringValue.isEmpty else {
            return
        }
        let deleteString = String(
            repeating: XCUIKeyboardKey.delete.rawValue,
            count: stringValue.count
        )
        typeText(deleteString)
    }
}

extension XCUIElement {
    /// Whether the element is fully inside the app's window. Unlike `isHittable`, it
    /// returns `false` for elements scrolled away instead of failing the test.
    var isOnScreen: Bool {
        guard exists, !frame.isEmpty else { return false }
        return XCUIApplication().windows.firstMatch.frame.contains(frame)
    }
}
