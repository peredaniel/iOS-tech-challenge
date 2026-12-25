import SnapshotTesting
import SwiftUI
import XCTest
@testable import ABA_Music

@MainActor
final class TrackDetailsViewTests: XCTestCase {
    private func assertDetailsSnapshot(
        _ viewModel: TrackDetailsViewModelType,
        orientation: ViewImageConfig.Orientation = .portrait,
        style: UIUserInterfaceStyle = .light,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertScreenSnapshot(
            of: NavigationStack { TrackDetailsView(viewModel: viewModel) },
            orientation: orientation,
            style: style,
            testName: testName,
            line: line
        )
    }

    func testViewLoadsSuccessfully_NoUrls() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withoutUrls)
    }

    func testViewLoadsSuccessfully_ArtworkUrl() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withArtworkUrl)
    }

    func testViewLoadsSuccessfully_PreviewUrl() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withPreviewUrl)
    }

    func testViewLoadsSuccessfully_WithBothUrls() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withBothUrls)
    }

    func testViewLoadsSuccessfully_WithBothUrls_DarkMode() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withBothUrls, style: .dark)
    }

    func testViewLoadsSuccessfully_WithBothUrls_Landscape() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withBothUrls, orientation: .landscape)
    }

    func testViewLoadsSuccessfully_LongStrings() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withLongStrings)
    }
}
