import Foundation

struct SearchResultCardModel {
    private static let dateFormatter = DateFormatter(format: "MMM dd, yyyy")

    let artworkUrl: URL?
    let name: String
    let releaseDate: String

    init(track: Track) {
        artworkUrl = URL(string: track.artworkUrl100)
        name = track.name
        releaseDate = Self.dateFormatter.string(from: Date(timeIntervalSince1970: track.releaseDate))
    }
}
