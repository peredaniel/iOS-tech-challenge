import Foundation

enum SearchServiceError: Swift.Error, Equatable, Sendable {
    case invalidURL
    case invalidQueryParameters
    case unexpectedStatusCode(Int)
    case parsingError
}

final class SearchService: Sendable {
    private enum QueryItemKey: String {
        case attribute
        case entity
        case limit
        case media
        case term
    }

    private let endpoint = "/search"
    private let baseUrl: String
    private let session: URLSession

    init(baseUrl: String, session: URLSession = .shared) {
        self.baseUrl = baseUrl
        self.session = session
    }
}

extension SearchService: SearchServiceType {
    func search(
        _ term: String,
        media: String,
        entity: String,
        attribute: String,
        limit: Int
    ) async throws -> SearchResponse {
        let url = try searchURL(term: term, media: media, entity: entity, attribute: attribute, limit: limit)

        // Network errors (no connection, timeouts, cancellation) are thrown as they are.
        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse, !(200..<300).contains(httpResponse.statusCode) {
            throw SearchServiceError.unexpectedStatusCode(httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(SearchResponse.self, from: data)
        } catch {
            throw SearchServiceError.parsingError
        }
    }
}

private extension SearchService {
    func searchURL(term: String, media: String, entity: String, attribute: String, limit: Int) throws -> URL {
        guard var urlComponents = URLComponents(string: baseUrl) else {
            throw SearchServiceError.invalidURL
        }

        urlComponents.path = endpoint
        urlComponents.queryItems = [
            URLQueryItem(
                name: QueryItemKey.term.rawValue,
                value: term.replacingOccurrences(of: " ", with: "+")
            ),
            URLQueryItem(name: QueryItemKey.media.rawValue, value: media),
            URLQueryItem(name: QueryItemKey.entity.rawValue, value: entity),
            URLQueryItem(name: QueryItemKey.attribute.rawValue, value: attribute),
            URLQueryItem(name: QueryItemKey.limit.rawValue, value: "\(limit)"),
        ]

        guard let url = urlComponents.url else {
            throw SearchServiceError.invalidQueryParameters
        }
        return url
    }
}
