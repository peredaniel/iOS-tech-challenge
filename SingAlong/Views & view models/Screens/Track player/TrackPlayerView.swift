import AVKit
import SwiftUI

/// Wraps `AVPlayerViewController` because SwiftUI's `VideoPlayer` always shows playback
/// controls, while the video preview must autoplay without them.
struct TrackPlayerView: UIViewControllerRepresentable {
    let viewModel: TrackPlayerViewModelType
    let onPlaybackStarted: @MainActor () -> Void

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let player = AVPlayer(playerItem: viewModel.playerItem)
        let controller = AVPlayerViewController()
        controller.showsPlaybackControls = false
        controller.player = player
        context.coordinator.observe(player, onPlaybackStarted: onPlaybackStarted)
        player.play()
        return controller
    }

    func updateUIViewController(_: AVPlayerViewController, context _: Context) {}

    static func dismantleUIViewController(_ controller: AVPlayerViewController, coordinator: Coordinator) {
        controller.player?.pause()
        coordinator.stopObserving()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        private var observation: NSKeyValueObservation?

        func observe(_ player: AVPlayer, onPlaybackStarted: @escaping @MainActor () -> Void) {
            observation = player.observe(\.timeControlStatus, options: [.initial, .new]) { player, _ in
                guard player.timeControlStatus == .playing else { return }
                // KVO calls this on the thread that changed the status.
                Task { @MainActor in onPlaybackStarted() }
            }
        }

        func stopObserving() {
            observation?.invalidate()
            observation = nil
        }
    }
}
