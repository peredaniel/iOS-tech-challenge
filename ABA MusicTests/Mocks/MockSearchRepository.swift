import Foundation
import Synchronization
@testable import ABA_Music

/// Answers immediately: "error" fails, "nothing" returns no artists, and any other term
/// returns 3 artists for albums, 5 for artists and 1 for songs.
final class MockSearchRepository: SearchRepositoryType {
    enum Search: Equatable, Sendable {
        case album(String)
        case artist(String)
        case song(String)
    }

    /// The searches received, in order.
    var searches: [Search] {
        recordedSearches.withLock { $0 }
    }

    private let recordedSearches = Mutex<[Search]>([])

    func searchMusicVideos(album: String) async throws -> [Artist] {
        record(.album(album))
        return try result(for: album, artistCount: 3).get()
    }

    func searchMusicVideos(artist: String) async throws -> [Artist] {
        record(.artist(artist))
        return try result(for: artist, artistCount: 5).get()
    }

    func searchMusicVideos(song: String) async throws -> [Artist] {
        record(.song(song))
        return try result(for: song, artistCount: 1).get()
    }

    private func record(_ search: Search) {
        recordedSearches.withLock { $0.append(search) }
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
