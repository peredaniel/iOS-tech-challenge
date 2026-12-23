import Foundation
import Observation
import os

@MainActor
@Observable
final class HomeViewModel {
    enum Content: Equatable {
        case welcome
        case noMatches(term: String)
        case results([Artist])
    }

    static let searchScopes: [SearchRepository.SearchScope] = [.artist, .song, .album]

    var searchTerm = "" {
        didSet {
            guard searchTerm != oldValue else { return }
            scheduleSearch(after: searchDelay)
        }
    }

    var searchScope: SearchRepository.SearchScope = .artist {
        didSet {
            guard searchScope != oldValue else { return }
            scheduleSearch(after: .zero)
        }
    }

    var isShowingError = false
    private(set) var isLoading = false
    private(set) var artists: [Artist] = []
    private(set) var lastSearchedTerm = ""

    /// The search in flight, if any. Exposed so tests can await it.
    @ObservationIgnored private(set) var searchTask: Task<Void, Never>?

    @ObservationIgnored private let repository: SearchRepositoryType
    @ObservationIgnored private let searchDelay: Duration
    @ObservationIgnored private let logger = Logger(subsystem: "com.prieto-martinez.tech-challenge", category: "Search")

    init(
        repository: SearchRepositoryType,
        searchDelay: Duration = .milliseconds(500)
    ) {
        self.repository = repository
        self.searchDelay = searchDelay
    }

    var content: Content {
        if !artists.isEmpty {
            return .results(artists)
        }
        return lastSearchedTerm.isEmpty ? .welcome : .noMatches(term: lastSearchedTerm)
    }

    func detailsViewModel(for track: Track) -> TrackDetailsViewModel {
        return TrackDetailsViewModel(track: track)
    }
}

private extension HomeViewModel {
    /// Cancels any pending search and starts a new one after `delay`, so that
    /// typing quickly only triggers a request for the last term.
    func scheduleSearch(after delay: Duration) {
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            if delay > .zero {
                do {
                    try await Task.sleep(for: delay)
                } catch {
                    return
                }
            }
            await self?.performSearch()
        }
    }

    func performSearch() async {
        let term = searchTerm
        guard !term.isEmpty else {
            artists = []
            lastSearchedTerm = ""
            isLoading = false
            return
        }

        isLoading = true
        let result = await search(term, in: searchScope)
        // A newer search replaced this one while it was in flight.
        guard !Task.isCancelled else { return }
        isLoading = false

        switch result {
        case .success(let artists):
            self.artists = artists.sorted()
            lastSearchedTerm = term
        case .failure(let error):
            logger.error("Search for '\(term, privacy: .private)' failed: \(error.localizedDescription)")
            isShowingError = true
        }
    }

    func search(
        _ term: String,
        in scope: SearchRepository.SearchScope
    ) async -> Result<[Artist], Error> {
        return await withCheckedContinuation { continuation in
            switch scope {
            case .album:
                repository.searchMusicVideos(album: term) { continuation.resume(returning: $0) }
            case .artist:
                repository.searchMusicVideos(artist: term) { continuation.resume(returning: $0) }
            case .song:
                repository.searchMusicVideos(song: term) { continuation.resume(returning: $0) }
            }
        }
    }
}

extension SearchRepository.SearchScope {
    var title: String {
        switch self {
        case .artist: return "Artist"
        case .song: return "Song"
        case .album: return "Album"
        }
    }
}
