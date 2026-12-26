extension Artist {
    init(searchResult: SearchResponse.Result) {
        self.init(
            identifier: searchResult.artistId,
            name: searchResult.artistName,
            tracks: []
        )
    }
}
