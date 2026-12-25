import XCTest
@testable import ABA_Music

@MainActor
final class SearchResultCardViewTests: XCTestCase {
    func testViewLoadsSuccessfully_ValidModel() {
        let track = Artist.generateArtist(index: 0).tracks[0]
        assertComponentSnapshot(of: SearchResultCardView(model: SearchResultCardModel(track: track)).padding())
    }

    func testViewLoadsSuccessfully_ValidModel_DarkMode() {
        let track = Artist.generateArtist(index: 0).tracks[0]
        assertComponentSnapshot(
            of: SearchResultCardView(model: SearchResultCardModel(track: track)).padding(),
            style: .dark
        )
    }

    func testViewLoadsSuccessfully_FallbackModel() {
        assertComponentSnapshot(of: SearchResultCardView(model: SearchResultCardModel(track: .fallback)).padding())
    }
}
