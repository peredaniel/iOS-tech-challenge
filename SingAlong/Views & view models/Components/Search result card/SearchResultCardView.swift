import SwiftUI

struct SearchResultCardView: View {
    private enum Constant {
        static let width: CGFloat = 132
        static let artworkSize: CGFloat = 108
        static let artworkCornerRadius: CGFloat = 5
        static let cornerRadius: CGFloat = 10
    }

    let model: SearchResultCardModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ArtworkImage(url: model.artworkUrl)
                .frame(width: Constant.artworkSize, height: Constant.artworkSize)
                .clipShape(RoundedRectangle(cornerRadius: Constant.artworkCornerRadius))
            Text(model.name)
                .font(.subheadline)
                .lineLimit(1)
            Text(model.releaseDate)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(width: Constant.width, alignment: .leading)
        .background {
            // The shadow goes on the card's shape only, not on its contents.
            RoundedRectangle(cornerRadius: Constant.cornerRadius)
                .fill(Color(.systemBackground))
                .shadow(color: Color(.systemGray).opacity(0.75), radius: 1, x: 1.5, y: 3)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(model.name)
        .accessibilityValue(model.releaseDate)
    }
}
