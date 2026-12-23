import SnapshotTesting
import SwiftUI
import XCTest

extension XCTestCase {
    /// Snapshots a whole screen on an iPhone-sized canvas.
    ///
    /// UIKit animations are disabled while the snapshot is taken: the search bar animates its
    /// scope bar when it gets focus, and on slower machines (CI) the snapshot would catch it halfway.
    func assertScreenSnapshot<Content: View>(
        of view: Content,
        fileID: StaticString = #fileID,
        file filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        UIView.setAnimationsEnabled(false)
        defer { UIView.setAnimationsEnabled(true) }
        assertSnapshot(
            of: view,
            as: .image(layout: .device(config: .iPhoneX)),
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }

    /// Snapshots a component at its natural size.
    func assertComponentSnapshot<Content: View>(
        of view: Content,
        fileID: StaticString = #fileID,
        file filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        assertSnapshot(
            of: view.background(Color.white),
            as: .image(layout: .sizeThatFits),
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }
}
