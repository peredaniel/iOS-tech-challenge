@testable import ABA_Music
import SwiftUI
import XCTest

@MainActor
final class TrackDetailsViewTests: XCTestCase {
    private func assertDetailsSnapshot(
        _ viewModel: TrackDetailsViewModelType,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertScreenSnapshot(
            of: NavigationStack { TrackDetailsView(viewModel: viewModel) },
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

    func testViewLoadsSuccessfully_LongStrings() {
        assertDetailsSnapshot(MockTrackDetailsViewModel.withLongStrings)
    }
}
