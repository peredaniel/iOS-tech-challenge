@testable import ABA_Music
import XCTest

@MainActor
final class HomeViewTests: XCTestCase {
    private func makeViewModel(searchingFor term: String? = nil) async -> HomeViewModel {
        let viewModel = HomeViewModel(
            repository: SearchRepository(service: MockSearchService()),
            searchDelay: .zero
        )
        if let term = term {
            viewModel.searchTerm = term
            await viewModel.searchTask?.value
        }
        return viewModel
    }

    func testInitialState() async {
        assertScreenSnapshot(of: HomeView(viewModel: await makeViewModel()))
    }

    func testSearchByArtistMultipleResults() async {
        assertScreenSnapshot(of: HomeView(viewModel: await makeViewModel(searchingFor: "Jackson")))
    }

    func testSearchByArtistSingleResult() async {
        assertScreenSnapshot(of: HomeView(viewModel: await makeViewModel(searchingFor: "Beatles")))
    }

    func testSearchWithoutResults() async {
        // MockSearchService serves EmptyResponse_artistTerm.json for this term.
        assertScreenSnapshot(of: HomeView(viewModel: await makeViewModel(searchingFor: "EmptyResponse")))
    }
}
