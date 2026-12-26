import XCTest
@testable import SingAlong

final class SearchResultRowModelTests: XCTestCase {
    func testModelFromArtistSortsTracksNewestFirst() {
        let artist = Artist.generateArtist(index: 5)

        let model = SearchResultRowModel(artist: artist)

        XCTAssertEqual(model.name, "Mock artist number 6")
        XCTAssertEqual(model.tracks, Array(artist.tracks.sorted().reversed()))
    }

    func testModelFromArtistWithoutTracks() {
        let model = SearchResultRowModel(artist: .fallback)

        XCTAssertEqual(model.name, "")
        XCTAssertTrue(model.tracks.isEmpty)
    }
}
