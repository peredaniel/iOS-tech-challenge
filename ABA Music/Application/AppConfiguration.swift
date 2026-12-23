import Foundation

enum AppEnvironment: String {
    case production
    case uiTests
}

extension AppEnvironment {
    static var current: AppEnvironment {
        return ProcessInfo.processInfo.environment["RUNNING_UI_TESTS"] == "1" ? .uiTests : .production
    }
}

struct AppConfiguration: Decodable {
    let baseUrl: String
}

extension AppConfiguration {
    init?(environment: AppEnvironment) {
        let configurationFileName = "AppConfiguration_\(environment.rawValue)"
        guard let url = Bundle.main.url(forResource: configurationFileName, withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let configuration = try? JSONDecoder().decode(AppConfiguration.self, from: data) else { return nil }
        self = configuration
    }
}
