import XCTest
@testable import SingAlong

final class SearchResultCardModelTests: XCTestCase {
    func testModelFromTrack() {
        let track = Artist.generateArtist(index: 0).tracks[0]

        let model = SearchResultCardModel(track: track)

        XCTAssertEqual(model.artworkUrl, URL(string: "https://mock-url.com"))
        XCTAssertEqual(model.name, "Mock track number 1")
        XCTAssertEqual(model.releaseDate, "Oct 15, 2019")
    }

    func testModelFromFallbackTrack() {
        let model = SearchResultCardModel(track: .fallback)

        XCTAssertNil(model.artworkUrl)
        XCTAssertEqual(model.name, "")
        XCTAssertEqual(model.releaseDate, "Jan 01, 1970")
    }
}
