import XCTest
@testable import ABA_Music

class SearchRepositoryTests: XCTestCase {
    var repository: SearchRepository!

    override func setUp() {
        super.setUp()
        repository = SearchRepository(service: MockSearchService())
    }

    override func tearDown() {
        repository = nil
        super.tearDown()
    }

    // MARK: Search by artist

    func testEmptyArtistStringReturnsEmptyResponse() async throws {
        let artists = try await repository.searchMusicVideos(artist: "")

        XCTAssertEqual(artists.count, 0)
    }

    func testValidArtistStringReturnsResponse_SingleArtist() async throws {
        let term = "Beatles"

        let artists = try await repository.searchMusicVideos(artist: term)

        XCTAssertEqual(artists.count, 1)
        XCTAssertEqual(
            artists.map { $0.name.lowercased() }.filter { $0.contains(term.lowercased()) }.count,
            artists.count
        )
        XCTAssertEqual(artists.flatMap(\.tracks).count, 24)
    }

    func testValidArtistStringReturnsResponse_MultipleArtists() async throws {
        let term = "Jackson"

        let artists = try await repository.searchMusicVideos(artist: term)

        XCTAssertEqual(artists.count, 10)
        XCTAssertEqual(
            artists.map { $0.name.lowercased() }.filter { $0.contains(term.lowercased()) }.count,
            artists.count
        )
        XCTAssertEqual(artists.flatMap(\.tracks).count, 110)
    }

    func testInvalidArtistStringReturnsError() async {
        await assertThrowsParsingError {
            try await self.repository.searchMusicVideos(artist: "Some non valid string")
        }
    }

    // MARK: Search by album

    func testEmptyAlbumStringReturnsEmptyResponse() async throws {
        let artists = try await repository.searchMusicVideos(album: "")

        XCTAssertEqual(artists.count, 0)
    }

    func testValidAlbumStringReturnsResponse_SingleArtist() async throws {
        let artists = try await repository.searchMusicVideos(album: "Rebirth")

        XCTAssertEqual(artists.count, 1)
        XCTAssertEqual(artists.flatMap(\.tracks).count, 1)
    }

    func testValidAlbumStringReturnsResponse_MultipleArtists() async throws {
        let artists = try await repository.searchMusicVideos(album: "Jackson")

        XCTAssertEqual(artists.count, 4)
        XCTAssertEqual(artists.flatMap(\.tracks).count, 44)
    }

    func testInvalidAlbumStringReturnsError() async {
        await assertThrowsParsingError {
            try await self.repository.searchMusicVideos(album: "Some non valid string")
        }
    }

    // MARK: Search by song

    func testEmptySongStringReturnsEmptyResponse() async throws {
        let artists = try await repository.searchMusicVideos(song: "")

        XCTAssertEqual(artists.count, 0)
    }

    func testValidSongStringReturnsResponse_SingleArtist() async throws {
        let term = "Lady Madonna"

        let artists = try await repository.searchMusicVideos(song: term)

        let tracks = artists.flatMap(\.tracks)
        XCTAssertEqual(artists.count, 1)
        XCTAssertEqual(tracks.map(\.name).filter { $0.contains(term) }.count, tracks.count)
        XCTAssertEqual(tracks.count, 1)
    }

    func testValidSongStringReturnsResponse_MultipleArtists() async throws {
        let term = "Jackson"

        let artists = try await repository.searchMusicVideos(song: term)

        let tracks = artists.flatMap(\.tracks)
        XCTAssertEqual(artists.count, 15)
        XCTAssertEqual(tracks.map(\.name).filter { $0.contains(term) }.count, tracks.count)
        XCTAssertEqual(tracks.count, 24)
    }

    func testInvalidSongStringReturnsError() async {
        await assertThrowsParsingError {
            try await self.repository.searchMusicVideos(song: "Some non valid string")
        }
    }
}

private extension SearchRepositoryTests {
    func assertThrowsParsingError(
        _ search: () async throws -> [Artist],
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            let artists = try await search()
            XCTFail("Expected a parsing error, got \(artists.count) artists", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? SearchServiceError, .parsingError, file: file, line: line)
        }
    }
}
