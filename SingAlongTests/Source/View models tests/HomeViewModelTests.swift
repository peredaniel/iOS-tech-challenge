import XCTest
@testable import SingAlong

@MainActor
final class HomeViewModelTests: XCTestCase {
    private func makeViewModel(searchDelay: Duration = .zero) -> (HomeViewModel, MockSearchRepository) {
        let repository = MockSearchRepository()
        return (HomeViewModel(repository: repository, searchDelay: searchDelay), repository)
    }

    // MARK: Initial state

    func testInitialStateShowsWelcomeMessage() {
        let (viewModel, repository) = makeViewModel()

        XCTAssertEqual(viewModel.content, .welcome)
        XCTAssertEqual(viewModel.searchScope, .artist)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.isShowingError)
        XCTAssertTrue(repository.searches.isEmpty)
    }

    // MARK: Search by scope

    func testArtistSearch() async {
        let (viewModel, repository) = makeViewModel()

        viewModel.searchTerm = "Jackson"
        await viewModel.searchTask?.value

        XCTAssertEqual(repository.searches, [.artist("Jackson")])
        XCTAssertEqual(viewModel.artists.count, 5)
        XCTAssertEqual(viewModel.content, .results(viewModel.artists))
        XCTAssertFalse(viewModel.isLoading)
    }

    func testSongSearch() async {
        let (viewModel, repository) = makeViewModel()

        viewModel.searchScope = .song
        await viewModel.searchTask?.value
        viewModel.searchTerm = "Lady Madonna"
        await viewModel.searchTask?.value

        XCTAssertEqual(repository.searches, [.song("Lady Madonna")])
        XCTAssertEqual(viewModel.artists.count, 1)
    }

    func testAlbumSearch() async {
        let (viewModel, repository) = makeViewModel()

        viewModel.searchScope = .album
        await viewModel.searchTask?.value
        viewModel.searchTerm = "Rebirth"
        await viewModel.searchTask?.value

        XCTAssertEqual(repository.searches, [.album("Rebirth")])
        XCTAssertEqual(viewModel.artists.count, 3)
    }

    func testResultsAreSortedByArtistName() async {
        let (viewModel, _) = makeViewModel()

        viewModel.searchTerm = "Jackson"
        await viewModel.searchTask?.value

        XCTAssertEqual(viewModel.artists.map(\.name), viewModel.artists.map(\.name).sorted())
    }

    // MARK: Debounce and cancellation

    func testTypingOnlySearchesForTheLastTerm() async {
        let (viewModel, repository) = makeViewModel(searchDelay: .milliseconds(50))

        viewModel.searchTerm = "J"
        viewModel.searchTerm = "Jack"
        viewModel.searchTerm = "Jackson"
        await viewModel.searchTask?.value

        XCTAssertEqual(repository.searches, [.artist("Jackson")])
    }

    func testChangingScopeSearchesImmediately() async {
        let (viewModel, repository) = makeViewModel(searchDelay: .seconds(60))

        viewModel.searchTerm = "Jackson"
        viewModel.searchScope = .song
        await viewModel.searchTask?.value

        XCTAssertEqual(repository.searches, [.song("Jackson")])
        XCTAssertEqual(viewModel.artists.count, 1)
    }

    // MARK: Empty results and errors

    func testSearchWithoutResultsShowsNoMatches() async {
        let (viewModel, _) = makeViewModel()

        viewModel.searchTerm = "nothing"
        await viewModel.searchTask?.value

        XCTAssertEqual(viewModel.content, .noMatches(term: "nothing"))
    }

    func testClearingSearchTermShowsWelcomeMessage() async {
        let (viewModel, repository) = makeViewModel()

        viewModel.searchTerm = "Jackson"
        await viewModel.searchTask?.value
        viewModel.searchTerm = ""
        await viewModel.searchTask?.value

        XCTAssertEqual(viewModel.content, .welcome)
        XCTAssertEqual(repository.searches, [.artist("Jackson")], "An empty term should not hit the repository")
    }

    func testSearchErrorShowsAlertAndKeepsPreviousResults() async {
        let (viewModel, _) = makeViewModel()

        viewModel.searchTerm = "Jackson"
        await viewModel.searchTask?.value
        viewModel.searchTerm = "error"
        await viewModel.searchTask?.value

        XCTAssertTrue(viewModel.isShowingError)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.artists.count, 5)
    }

    // MARK: Navigation

    func testDetailsViewModelForTrack() {
        let (viewModel, _) = makeViewModel()
        let track = Artist.generateArtist(index: 0).tracks[0]

        let detailsViewModel = viewModel.detailsViewModel(for: track)

        XCTAssertEqual(detailsViewModel.trackName, track.name)
        XCTAssertEqual(detailsViewModel.artistName, track.artist.name)
    }
}
