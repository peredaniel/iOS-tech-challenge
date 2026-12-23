@testable import ABA_Music
import SwiftUI
import XCTest

final class SearchResultRowViewTests: XCTestCase {
    /// Rows are rendered the way the home screen shows them: in a plain list inside a
    /// navigation stack, which their cards' navigation links need to render enabled.
    private func assertRowSnapshot(
        for artist: Artist,
        testName: String = #function,
        line: UInt = #line
    ) {
        let view = NavigationStack {
            List {
                SearchResultRowView(model: SearchResultRowModel(artist: artist))
            }
            .listStyle(.plain)
            .toolbar(.hidden, for: .navigationBar)
        }
        assertScreenSnapshot(of: view, testName: testName, line: line)
    }

    func testViewLoadsSuccessfully_NoTracks() {
        assertRowSnapshot(for: .fallback)
    }

    func testViewLoadsSuccessfully_SingleTrack() {
        assertRowSnapshot(for: Artist.generateArtist(index: 0))
    }

    func testViewLoadsSuccessfully_MultipleTracks() {
        assertRowSnapshot(for: Artist.generateArtist(index: 5))
    }
}
