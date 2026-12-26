import SwiftUI

@main
struct SingAlongApp: App {
    private enum Constant {
        static let memoryCacheCapacity = 20 * 1024 * 1024
        static let diskCacheCapacity = 100 * 1024 * 1024
    }

    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var homeViewModel: HomeViewModel

    init() {
        guard let configuration = AppConfiguration(environment: .current) else {
            fatalError("The app can not run without the proper configuration parameters!")
        }
        // AsyncImage loads through URLSession.shared, so a larger shared cache keeps artwork around.
        URLCache.shared = URLCache(
            memoryCapacity: Constant.memoryCacheCapacity,
            diskCapacity: Constant.diskCacheCapacity
        )
        let searchService = SearchService(baseUrl: configuration.baseUrl)
        _homeViewModel = State(initialValue: HomeViewModel(repository: SearchRepository(service: searchService)))
    }

    var body: some Scene {
        WindowGroup {
            HomeView(viewModel: homeViewModel)
        }
    }
}
