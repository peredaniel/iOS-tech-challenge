import Foundation
@testable import ABA_Music

/// Answers immediately: "error" fails, "nothing" returns no artists, and any other term
/// returns 3 artists for albums, 5 for artists and 1 for songs.
final class MockSearchRepository: SearchRepositoryType {
    enum Search: Equatable {
        case album(String)
        case artist(String)
        case song(String)
    }

    private(set) var searches: [Search] = []

    func searchMusicVideos(album: String) async throws -> [Artist] {
        searches.append(.album(album))
        return try result(for: album, artistCount: 3).get()
    }

    func searchMusicVideos(artist: String) async throws -> [Artist] {
        searches.append(.artist(artist))
        return try result(for: artist, artistCount: 5).get()
    }

    func searchMusicVideos(song: String) async throws -> [Artist] {
        searches.append(.song(song))
        return try result(for: song, artistCount: 1).get()
    }

    private func result(for term: String, artistCount: Int) -> Result<[Artist], Error> {
        switch term {
        case "error":
            .failure(SearchServiceError.invalidQueryParameters)
        case "nothing":
            .success([])
        default:
            .success((0..<artistCount).map { Artist.generateArtist(index: $0) })
        }
    }
}
