import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _: UIApplication,
        supportedInterfaceOrientationsFor _: UIWindow?
    ) -> UIInterfaceOrientationMask {
        return OrientationController.supportedOrientations
    }
}

/// SwiftUI has no per-screen orientation API, so screens declare the orientations
/// they support here and the app delegate relays them to UIKit.
@MainActor
enum OrientationController {
    private(set) static var supportedOrientations: UIInterfaceOrientationMask = .portrait

    static func allow(_ orientations: UIInterfaceOrientationMask) {
        supportedOrientations = orientations
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        windowScene.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
        windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: orientations))
    }
}
