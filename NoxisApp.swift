import SwiftUI

@main
struct NoxisApp: App {
    @StateObject private var store = NoxisStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(store.darkMode ? .dark : .light)
                .tint(store.accent)
        }
    }
}
