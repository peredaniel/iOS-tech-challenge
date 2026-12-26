import Foundation
import Synchronization

/// Answers every request of a `URLSession` built with `MockURLProtocol.session()` through
/// `requestHandler`, and records the requests, so services can be tested without a network.
final class MockURLProtocol: URLProtocol {
    typealias RequestHandler = @Sendable (URLRequest) throws -> (HTTPURLResponse, Data)

    private struct State {
        var requestHandler: RequestHandler?
        var requests: [URLRequest] = []
    }

    private static let state = Mutex(State())

    /// Returns the response for a request, or throws to simulate a network error.
    static var requestHandler: RequestHandler? {
        get { state.withLock { $0.requestHandler } }
        set { state.withLock { $0.requestHandler = newValue } }
    }

    /// The requests received since the last `reset()`, in order.
    static var requests: [URLRequest] {
        state.withLock { $0.requests }
    }

    static func session() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    static func reset() {
        state.withLock { $0 = State() }
    }

    override class func canInit(with _: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        let handler = MockURLProtocol.state.withLock { state in
            state.requests.append(request)
            return state.requestHandler
        }
        guard let handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
