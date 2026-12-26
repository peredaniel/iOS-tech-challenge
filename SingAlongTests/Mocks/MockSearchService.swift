import Foundation
@testable import SingAlong

/// Serves the JSON files in `Resources/` named `<term>_<attribute>.json`, and fails with
/// `SearchServiceError.parsingError` when there's none for the term.
final class MockSearchService: SearchServiceType {
    func search(
        _ term: String,
        media _: String = "",
        entity _: String = "",
        attribute: String = "",
        limit _: Int = 0
    ) async throws -> SearchResponse {
        guard let data = loadFromBundle("\(term)_\(attribute)"),
              let response = try? JSONDecoder().decode(SearchResponse.self, from: data)
        else {
            throw SearchServiceError.parsingError
        }
        return response
    }
}

private extension MockSearchService {
    func loadFromBundle(_ fileName: String) -> Data? {
        var file = fileName
        if file.starts(with: "_") {
            file = "EmptyResponse" + fileName
        }
        guard let url = Bundle(for: MockSearchService.self).url(forResource: file, withExtension: "json") else {
            return nil
        }
        return try? Data(contentsOf: url)
    }
}
