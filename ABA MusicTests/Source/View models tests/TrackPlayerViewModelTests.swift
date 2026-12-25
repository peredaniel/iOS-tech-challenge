import AVFoundation
import XCTest
@testable import ABA_Music

/// `AVPlayerItem.asset` is isolated to the main actor.
@MainActor
class TrackPlayerViewModelTests: XCTestCase {
    func testViewModelPublicAPI() {
        let track = Artist.generateArtist(index: 0).tracks.first!
        let viewModel: TrackPlayerViewModelType = TrackPlayerViewModel(url: URL(string: track.previewUrl)!)
        let expectedAVPlayerItem = AVPlayerItem(url: URL(string: "https://mock-url.com")!)
        XCTAssertEqual((viewModel.playerItem.asset as! AVURLAsset).url, (expectedAVPlayerItem.asset as! AVURLAsset).url)
    }
}
