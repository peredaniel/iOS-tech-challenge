/// A music video. Two tracks are equal when they have the same identifier. `artist` is
/// the track's artist without their tracks.
struct Track: Sendable, Equatable, Comparable {
    let identifier: Int
    let artist: Artist
    let name: String
    let previewUrl: String
    let artworkUrl100: String
    let primaryGenreName: String
    let country: String
    let releaseDate: Double

    static func == (lhs: Track, rhs: Track) -> Bool {
        lhs.identifier == rhs.identifier
    }

    static func < (lhs: Track, rhs: Track) -> Bool {
        lhs.releaseDate < rhs.releaseDate
    }
}

extension Track {
    static var fallback: Track {
        Track(
            identifier: 0,
            artist: .fallback,
            name: "",
            previewUrl: "",
            artworkUrl100: "",
            primaryGenreName: "",
            country: "",
            releaseDate: 0
        )
    }
}

extension Track: Identifiable, Hashable {
    var id: Int {
        identifier
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }
}
