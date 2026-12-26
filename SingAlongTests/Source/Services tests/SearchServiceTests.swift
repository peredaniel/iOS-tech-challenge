import XCTest
@testable import SingAlong

final class SearchServiceTests: XCTestCase {
    private static let baseUrl = "https://itunes.example.com"
    private var service: SearchService!

    override func setUp() {
        super.setUp()
        MockURLProtocol.reset()
        service = SearchService(baseUrl: Self.baseUrl, session: MockURLProtocol.session())
    }

    override func tearDown() {
        MockURLProtocol.reset()
        service = nil
        super.tearDown()
    }

    func testSearchRequestsTheSearchEndpoint() async throws {
        MockURLProtocol.requestHandler = { _ in try Self.response(statusCode: 200, fixture: "Beatles_artistTerm") }

        _ = try await search("The Beatles")

        XCTAssertEqual(
            MockURLProtocol.requests.map(\.url?.absoluteString),
            [
                "\(Self.baseUrl)/search?term=The+Beatles&media=musicVideo&entity=musicVideo&attribute=artistTerm&limit=200",
            ]
        )
    }

    func testSearchDecodesTheResponse() async throws {
        MockURLProtocol.requestHandler = { _ in try Self.response(statusCode: 200, fixture: "Beatles_artistTerm") }

        let response = try await search("Beatles")

        XCTAssertEqual(response.resultCount, 24)
        XCTAssertEqual(response.results.count, 24)
        XCTAssertEqual(response.results.first?.artistName, "The Beatles")
    }

    func testSearchThrowsOnUnexpectedStatusCode() async {
        MockURLProtocol.requestHandler = { _ in try Self.response(statusCode: 400, body: Data("{}".utf8)) }

        await assertSearchThrows(SearchServiceError.unexpectedStatusCode(400))
    }

    func testSearchThrowsParsingErrorOnInvalidBody() async {
        MockURLProtocol.requestHandler = { _ in try Self.response(statusCode: 200, body: Data("not json".utf8)) }

        await assertSearchThrows(SearchServiceError.parsingError)
    }

    func testSearchRethrowsNetworkErrors() async {
        MockURLProtocol.requestHandler = { _ in throw URLError(.notConnectedToInternet) }

        do {
            _ = try await search("Beatles")
            XCTFail("Expected a network error")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .notConnectedToInternet)
        }
    }

    func testSearchThrowsOnInvalidBaseUrl() async {
        service = SearchService(baseUrl: "http://host:port", session: MockURLProtocol.session())

        await assertSearchThrows(SearchServiceError.invalidURL)
        XCTAssertTrue(MockURLProtocol.requests.isEmpty, "No request should be sent")
    }
}

private extension SearchServiceTests {
    static func response(statusCode: Int, fixture: String) throws -> (HTTPURLResponse, Data) {
        let url = try XCTUnwrap(Bundle(for: MockSearchService.self).url(forResource: fixture, withExtension: "json"))
        return try response(statusCode: statusCode, body: Data(contentsOf: url))
    }

    static func response(statusCode: Int, body: Data) throws -> (HTTPURLResponse, Data) {
        let response = try XCTUnwrap(
            HTTPURLResponse(
                url: XCTUnwrap(URL(string: baseUrl)),
                statusCode: statusCode,
                httpVersion: nil,
                headerFields: nil
            )
        )
        return (response, body)
    }

    func search(_ term: String) async throws -> SearchResponse {
        try await service.search(term, media: "musicVideo", entity: "musicVideo", attribute: "artistTerm", limit: 200)
    }

    func assertSearchThrows(
        _ expectedError: SearchServiceError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            _ = try await search("Beatles")
            XCTFail("Expected \(expectedError)", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? SearchServiceError, expectedError, file: file, line: line)
        }
    }
}
