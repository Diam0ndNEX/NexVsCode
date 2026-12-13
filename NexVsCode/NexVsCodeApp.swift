import SwiftUI

@main
struct NexVsCodeApp: App {
    @StateObject private var store = ServerStore()
    @StateObject private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            ServerListView()
                .environmentObject(store)
                .environmentObject(settings)
        }
    }
}