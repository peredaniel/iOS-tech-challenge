protocol SearchRepositoryType: Sendable {
    func searchMusicVideos(album: String) async throws -> [Artist]
    func searchMusicVideos(artist: String) async throws -> [Artist]
    func searchMusicVideos(song: String) async throws -> [Artist]
}
