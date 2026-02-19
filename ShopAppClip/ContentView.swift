import SwiftUI
import ShopCore

struct ContentView: View {
    var body: some View {
        CatalogView()
    }
}

#Preview {
    ContentView()
        .environmentObject(AppCoordinator())
}
