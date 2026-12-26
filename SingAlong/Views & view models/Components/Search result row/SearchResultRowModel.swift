struct SearchResultRowModel {
    let name: String
    /// The artist's tracks, newest first.
    let tracks: [Track]

    init(artist: Artist) {
        name = artist.name
        tracks = artist.tracks.sorted().reversed()
    }
}
