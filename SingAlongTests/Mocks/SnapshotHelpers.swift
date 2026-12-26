import SnapshotTesting
import SwiftUI
import XCTest

extension ViewImageConfig {
    /// iPhone 18 Pro, the device CI runs on. SnapshotTesting's newest built-in configuration is the
    /// iPhone 13 Pro Max, so the screen size and safe areas are declared here.
    static func iPhone18Pro(
        _ orientation: Orientation = .portrait,
        style: UIUserInterfaceStyle = .light
    ) -> ViewImageConfig {
        let safeArea: UIEdgeInsets
        let size: CGSize
        switch orientation {
        case .landscape:
            safeArea = UIEdgeInsets(top: 0, left: 62, bottom: 20, right: 62)
            size = CGSize(width: 874, height: 402)
        case .portrait:
            safeArea = UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
            size = CGSize(width: 402, height: 874)
        }
        let traits = UITraitCollection { traits in
            traits.userInterfaceIdiom = .phone
            traits.displayScale = 3
            // Wide color renders 16-bit images, whose window captures vary between runs.
            traits.displayGamut = .SRGB
            traits.layoutDirection = .leftToRight
            traits.preferredContentSizeCategory = .large
            traits.userInterfaceStyle = style
            traits.horizontalSizeClass = .compact
            traits.verticalSizeClass = orientation == .portrait ? .regular : .compact
        }
        return ViewImageConfig(safeArea: safeArea, size: size, traits: traits)
    }
}

@MainActor
extension XCTestCase {
    /// Snapshots a whole screen on an iPhone 18 Pro canvas.
    ///
    /// Off-screen rendering skips materials, such as the search bar's glass. Screens that show
    /// them pass `inKeyWindow` to render in the test host's window instead, with its appearance
    /// matching the snapshot's and UIKit animations off, so that nothing is caught mid-transition.
    /// Avoid it for screens with endless animations, such as a spinner: they never match.
    func assertScreenSnapshot(
        of view: some View,
        orientation: ViewImageConfig.Orientation = .portrait,
        style: UIUserInterfaceStyle = .light,
        inKeyWindow: Bool = false,
        fileID: StaticString = #fileID,
        file filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        let window = inKeyWindow ? Self.keyWindow : nil
        let previousStyle = window?.overrideUserInterfaceStyle ?? .unspecified
        window?.overrideUserInterfaceStyle = style
        UIView.setAnimationsEnabled(!inKeyWindow)
        defer {
            window?.overrideUserInterfaceStyle = previousStyle
            UIView.setAnimationsEnabled(true)
        }

        let config = ViewImageConfig.iPhone18Pro(orientation, style: style)
        assertSnapshot(
            of: view,
            as: .image(
                drawHierarchyInKeyWindow: inKeyWindow,
                // In the window, a few anti-aliased corners differ slightly from run to run, so
                // up to 0.01% of the pixels (about 300) may differ.
                precision: inKeyWindow ? 0.9999 : 1,
                perceptualPrecision: inKeyWindow ? 0.98 : 1,
                layout: .device(config: config),
                traits: config.traits
            ),
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }

    private static var keyWindow: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first
    }

    /// Snapshots a component at its natural size, on the system background of the given style.
    func assertComponentSnapshot(
        of view: some View,
        style: UIUserInterfaceStyle = .light,
        fileID: StaticString = #fileID,
        file filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        let traits = UITraitCollection { traits in
            traits.displayScale = 3
            traits.userInterfaceStyle = style
        }
        assertSnapshot(
            of: view.background(Color(uiColor: .systemBackground)),
            as: .image(layout: .sizeThatFits, traits: traits),
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }
}
