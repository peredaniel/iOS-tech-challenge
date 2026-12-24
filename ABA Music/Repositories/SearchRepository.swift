class SearchRepository {
    private enum SearchParameters {
        static let media = "musicVideo"
        static let entity = "musicVideo"
        static let limit: Int = 200
    }

    enum SearchScope: String {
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

    func parseSearchResults(_ results: [SearchResponse.Result]) -> [Artist] {
        var artists: [Artist] = []
        for result in results {
            guard result.previewUrl != nil else { continue }
            let artist = Artist(searchResult: result)
            if let foundArtist = artists.first(where: { $0.identifier == artist.identifier }) {
                foundArtist.tracks.append(Track(searchResult: result))
            } else {
                artist.tracks.append(Track(searchResult: result))
                artists.append(artist)
            }
        }
        return artists
    }
}
