import XCTest
@testable import ABA_Music

@MainActor
final class HomeViewTests: XCTestCase {
    private func makeViewModel(searchingFor term: String? = nil) async -> HomeViewModel {
        let viewModel = HomeViewModel(
            repository: SearchRepository(service: MockSearchService()),
            searchDelay: .zero
        )
        if let term {
            viewModel.searchTerm = term
            await viewModel.searchTask?.value
        }
        return viewModel
    }

    func testInitialState() async {
        await assertScreenSnapshot(of: HomeView(viewModel: makeViewModel()))
    }

    func testSearchByArtistMultipleResults() async {
        await assertScreenSnapshot(of: HomeView(viewModel: makeViewModel(searchingFor: "Jackson")))
    }

    func testSearchByArtistSingleResult() async {
        await assertScreenSnapshot(of: HomeView(viewModel: makeViewModel(searchingFor: "Beatles")))
    }

    func testSearchWithoutResults() async {
        // MockSearchService serves EmptyResponse_artistTerm.json for this term.
        await assertScreenSnapshot(of: HomeView(viewModel: makeViewModel(searchingFor: "EmptyResponse")))
    }
}
