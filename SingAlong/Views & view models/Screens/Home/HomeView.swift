import SwiftUI

struct HomeView: View {
    private enum Constant {
        static let title = "Sing Along!"
        static let searchPrompt = "Type in to search..."
        static let welcomeMessage = "Search for your favorite artists, songs or albums and sing along!\n\n🎵"
        static let errorTitle = "Something went wrong"
        static let errorMessage = "An error occurred while executing your search. Please try again later."
    }

    @Bindable var viewModel: HomeViewModel
    @State private var isSearchPresented = true
    @FocusState private var isSearchFieldFocused: Bool

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(Constant.title)
                .navigationBarTitleDisplayMode(.inline)
                .searchable(
                    text: $viewModel.searchTerm,
                    isPresented: $isSearchPresented,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: Constant.searchPrompt
                )
                .searchFocused($isSearchFieldFocused)
                .searchScopes($viewModel.searchScope, activation: .onSearchPresentation) {
                    ForEach(HomeViewModel.searchScopes, id: \.self) { scope in
                        Text(scope.title).tag(scope)
                    }
                }
                .onSubmit(of: .search) { isSearchFieldFocused = false }
                .toolbar {
                    if viewModel.isLoading {
                        ToolbarItem(placement: .topBarTrailing) {
                            ProgressView()
                        }
                    }
                }
                .alert(Constant.errorTitle, isPresented: $viewModel.isShowingError) {
                    Button("Ok", role: .cancel) {}
                } message: {
                    Text(Constant.errorMessage)
                }
                .navigationDestination(for: Track.self) { track in
                    TrackDetailsView(viewModel: viewModel.detailsViewModel(for: track))
                }
                .onAppear {
                    isSearchPresented = true
                    isSearchFieldFocused = true
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.content {
        case .welcome:
            MessageView(text: Constant.welcomeMessage, font: .system(size: 21), color: .secondary)
                .accessibilityIdentifier("welcomeLabel")
        case let .noMatches(term):
            MessageView(
                text: "No matches found for your search:\n'\(term)'\n\n🤯",
                font: .system(size: 19),
                color: .primary
            )
            .accessibilityIdentifier("emptyResponseLabel")
        case let .results(artists):
            List(artists) { artist in
                SearchResultRowView(model: SearchResultRowModel(artist: artist))
            }
            .listStyle(.plain)
            .scrollDismissesKeyboard(.immediately)
            .simultaneousGesture(TapGesture().onEnded { isSearchFieldFocused = false })
        }
    }
}

private struct MessageView: View {
    let text: String
    let font: Font
    let color: Color

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(color)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
