import SwiftUI
import XCTest
@testable import SingAlong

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

    /// Home screens render in the key window, so that the search bar's glass shows.
    private func assertHomeSnapshot(
        searchingFor term: String? = nil,
        style: UIUserInterfaceStyle = .light,
        testName: String = #function,
        line: UInt = #line
    ) async {
        let view = await HomeView(viewModel: makeViewModel(searchingFor: term))
        assertScreenSnapshot(of: view, style: style, inKeyWindow: true, testName: testName, line: line)
    }

    func testInitialState() async {
        await assertHomeSnapshot()
    }

    func testSearchByArtistMultipleResults() async {
        await assertHomeSnapshot(searchingFor: "Jackson")
    }

    func testSearchByArtistMultipleResults_DarkMode() async {
        await assertHomeSnapshot(searchingFor: "Jackson", style: .dark)
    }

    func testSearchByArtistSingleResult() async {
        await assertHomeSnapshot(searchingFor: "Beatles")
    }

    func testSearchWithoutResults() async {
        // MockSearchService serves EmptyResponse_artistTerm.json for this term.
        await assertHomeSnapshot(searchingFor: "EmptyResponse")
    }
}
