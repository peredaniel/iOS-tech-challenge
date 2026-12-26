import SwiftUI

struct SearchResultRowView: View {
    private enum Constant {
        static let horizontalPadding: CGFloat = 16
        static let cardSpacing: CGFloat = 16
    }

    let model: SearchResultRowModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(model.name)
                .font(.title2.bold())
                .padding(.horizontal, Constant.horizontalPadding)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: Constant.cardSpacing) {
                    ForEach(model.tracks) { track in
                        NavigationLink(value: track) {
                            SearchResultCardView(model: SearchResultCardModel(track: track))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Constant.horizontalPadding)
                // Leaves room for the cards' shadow, which the scroll view would clip.
                .padding(.vertical, 8)
            }
        }
        .padding(.vertical, 8)
        .listRowInsets(EdgeInsets())
    }
}
