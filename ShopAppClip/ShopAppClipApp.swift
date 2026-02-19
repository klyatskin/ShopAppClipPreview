import SwiftUI
import ShopCore

@main
struct ShopAppClipApp: App {
    @StateObject private var coordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(coordinator)
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    guard let url = activity.webpageURL else { return }
                    coordinator.handleIncomingURL(url)
                }
                .task {
                    coordinator.bootstrapIfNeeded()
                }
        }
    }
}
