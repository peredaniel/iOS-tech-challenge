@testable import ABA_Music
import XCTest

final class SearchResultCardViewTests: XCTestCase {
    func testViewLoadsSuccessfully_ValidModel() {
        let track = Artist.generateArtist(index: 0).tracks[0]
        assertComponentSnapshot(of: SearchResultCardView(model: SearchResultCardModel(track: track)).padding(), width: 180)
    }

    func testViewLoadsSuccessfully_FallbackModel() {
        assertComponentSnapshot(of: SearchResultCardView(model: SearchResultCardModel(track: .fallback)).padding(), width: 180)
    }
}
