import SnapshotTesting
import SwiftUI
import XCTest

extension XCTestCase {
    /// Snapshots a whole screen on an iPhone-sized canvas.
    func assertScreenSnapshot<Content: View>(
        of view: Content,
        file: StaticString = #file,
        testName: String = #function,
        line: UInt = #line
    ) {
        let controller = UIHostingController(rootView: view)
        assertSnapshot(matching: controller, as: .image(on: .iPhoneX), file: file, testName: testName, line: line)
    }

    /// Snapshots a component at its natural height on an iPhone-wide canvas.
    func assertComponentSnapshot<Content: View>(
        of view: Content,
        width: CGFloat = 375,
        file: StaticString = #file,
        testName: String = #function,
        line: UInt = #line
    ) {
        let controller = UIHostingController(rootView: view.background(Color.white))
        let fittingSize = controller.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude))
        assertSnapshot(
            matching: controller,
            as: .image(size: CGSize(width: width, height: fittingSize.height)),
            file: file,
            testName: testName,
            line: line
        )
    }
}
