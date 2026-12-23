import SwiftUI

struct TrackDetailsView: View {
    private enum Constant {
        static let playerAspectRatio: CGFloat = 9 / 16
        static let artworkSize: CGFloat = 60
        static let unavailableMessage = "This video preview is not available."
    }

    let viewModel: TrackDetailsViewModelType

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var isPlaying = false

    /// On iPhone, a compact vertical size class means landscape: the video takes the whole screen.
    private var isFullScreen: Bool {
        return verticalSizeClass == .compact
    }

    var body: some View {
        GeometryReader { proxy in
            // The player stays in the same place in the hierarchy in both orientations,
            // so that rotating resizes it instead of restarting the playback.
            ZStack(alignment: .top) {
                ScrollView {
                    trackInformation
                        .padding(.top, proxy.size.width * Constant.playerAspectRatio + 16)
                        .padding([.horizontal, .bottom])
                }
                player
                    .frame(
                        width: proxy.size.width,
                        height: isFullScreen ? proxy.size.height : proxy.size.width * Constant.playerAspectRatio
                    )
            }
        }
        .ignoresSafeArea(edges: isFullScreen ? .all : [])
        .background(isFullScreen ? Color.black : Color(.systemBackground))
        .navigationTitle(viewModel.trackName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(isFullScreen ? .hidden : .visible, for: .navigationBar)
        .statusBarHidden(isFullScreen)
        .onAppear { OrientationController.allow(.allButUpsideDown) }
        .onDisappear { OrientationController.allow(.portrait) }
    }

    private var player: some View {
        ZStack {
            Color.black
            if let previewUrl = viewModel.previewUrl {
                TrackPlayerView(viewModel: TrackPlayerViewModel(url: previewUrl)) {
                    isPlaying = true
                }
                if !isPlaying {
                    ProgressView()
                        .tint(.white)
                        .controlSize(.large)
                }
            } else {
                Text(Constant.unavailableMessage)
                    .foregroundStyle(.white)
                    .padding()
            }
        }
    }

    private var trackInformation: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 16) {
                ArtworkImage(url: viewModel.artworkUrl)
                    .frame(width: Constant.artworkSize, height: Constant.artworkSize)
                    .background(Color.white)
                    .clipped()
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.trackName)
                    Text(viewModel.artistName)
                }
                .font(.title3)
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 5))
            Text("Genre: \(viewModel.trackGenre)")
            Text("Country: \(viewModel.trackCountry)")
            if let releaseDate = viewModel.releaseDate {
                Text("Release date: \(releaseDate)")
            }
        }
    }
}
