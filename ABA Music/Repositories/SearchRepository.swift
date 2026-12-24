final class SearchRepository: Sendable {
    private enum SearchParameters {
        static let media = "musicVideo"
        static let entity = "musicVideo"
        static let limit: Int = 200
    }

    enum SearchScope: String, Sendable {
        case album = "albumTerm"
        case artist = "artistTerm"
        case song = "songTerm"
    }

    private let service: SearchServiceType

    init(service: SearchServiceType) {
        self.service = service
    }
}

extension SearchRepository: SearchRepositoryType {
    func searchMusicVideos(album: String) async throws -> [Artist] {
        try await searchMusicVideos(album, in: .album)
    }

    func searchMusicVideos(artist: String) async throws -> [Artist] {
        try await searchMusicVideos(artist, in: .artist)
    }

    func searchMusicVideos(song: String) async throws -> [Artist] {
        try await searchMusicVideos(song, in: .song)
    }
}

private extension SearchRepository {
    func searchMusicVideos(_ term: String, in scope: SearchScope) async throws -> [Artist] {
        let response = try await service.search(
            term,
            media: SearchParameters.media,
            entity: SearchParameters.entity,
            attribute: scope.rawValue,
            limit: SearchParameters.limit
        )
        return parseSearchResults(response.results)
    }

    /// Groups the results that have a preview by artist, keeping the order in which
    /// each artist first appears.
    func parseSearchResults(_ results: [SearchResponse.Result]) -> [Artist] {
        var artists: [Artist] = []
        var indexByArtistId: [Int: Int] = [:]
        for result in results where result.previewUrl != nil {
            let track = Track(searchResult: result)
            if let index = indexByArtistId[result.artistId] {
                artists[index].tracks.append(track)
            } else {
                indexByArtistId[result.artistId] = artists.count
                artists.append(Artist(identifier: result.artistId, name: result.artistName, tracks: [track]))
            }
        }
        return artists
    }
}
