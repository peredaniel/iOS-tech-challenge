protocol SearchServiceType: Sendable {
    func search(
        _ term: String,
        media: String,
        entity: String,
        attribute: String,
        limit: Int
    ) async throws -> SearchResponse
}
