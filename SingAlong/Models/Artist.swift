/// An artist and the tracks found for them. Two artists are equal when they have the
/// same identifier, whatever tracks each one holds.
struct Artist: Sendable, Equatable, Comparable {
    let identifier: Int
    let name: String
    var tracks: [Track]

    static func == (lhs: Artist, rhs: Artist) -> Bool {
        lhs.identifier == rhs.identifier
    }

    static func < (lhs: Artist, rhs: Artist) -> Bool {
        lhs.name.compare(rhs.name) == .orderedAscending
    }
}

extension Artist {
    static var fallback: Artist {
        Artist(identifier: 0, name: "", tracks: [])
    }
}

extension Artist: Identifiable {
    var id: Int {
        identifier
    }
}
