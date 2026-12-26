import SwiftUI

/// Remote artwork with a local placeholder while it loads or if it fails.
struct ArtworkImage: View {
    let url: URL?

    var body: some View {
        AsyncImage(url: url, transaction: Transaction(animation: .easeInOut(duration: 0.2))) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Image(.trackPlaceholder)
                    .resizable()
                    .scaledToFit()
            }
        }
    }
}
