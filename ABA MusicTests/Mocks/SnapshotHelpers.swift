import SnapshotTesting
import SwiftUI
import XCTest

extension XCTestCase {
    /// Snapshots a whole screen on an iPhone-sized canvas.
    func assertScreenSnapshot(
        of view: some View,
        fileID: StaticString = #fileID,
        file filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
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
    func assertComponentSnapshot(
        of view: some View,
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
