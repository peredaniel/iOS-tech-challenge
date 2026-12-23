@testable import ABA_Music
import Foundation

/// Answers synchronously: "error" fails, "nothing" returns no artists, and any other term
/// returns 3 artists for albums, 5 for artists and 1 for songs.
final class MockSearchRepository: SearchRepositoryType {
    enum Search: Equatable {
        case album(String)
        case artist(String)
        case song(String)
    }

    private(set) var searches: [Search] = []

    func searchMusicVideos(album: String, completion: @escaping (Result<[Artist], Error>) -> Void) {
        searches.append(.album(album))
        completion(result(for: album, artistCount: 3))
    }

    func searchMusicVideos(artist: String, completion: @escaping (Result<[Artist], Error>) -> Void) {
        searches.append(.artist(artist))
        completion(result(for: artist, artistCount: 5))
    }

    func searchMusicVideos(song: String, completion: @escaping (Result<[Artist], Error>) -> Void) {
        searches.append(.song(song))
        completion(result(for: song, artistCount: 1))
    }

    private func result(for term: String, artistCount: Int) -> Result<[Artist], Error> {
        switch term {
        case "error":
            return .failure(SearchServiceError.invalidQueryParameters)
        case "nothing":
            return .success([])
        default:
            return .success((0..<artistCount).map { Artist.generateArtist(index: $0) })
        }
    }
}
