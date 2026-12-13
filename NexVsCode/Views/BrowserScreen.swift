import SwiftUI
import UIKit

/// Full-screen browser for one server: web view edge to edge, floating menu,
/// error overlay, keep-awake handling.
struct BrowserScreen: View {
    @EnvironmentObject var store: ServerStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    let server: Server

    @StateObject private var controller = WebController()
    @State private var coordinator: WebCoordinator
    @State private var showMenu = false
    @State private var showSettings = false
    @State private var showKeyBar: Bool
    @State private var keepAwake: Bool

    init(server: Server, settings: AppSettings) {
        // Local instances avoid "used before being initialized" in a view init.
        let controller = WebController()
        self.server = server
        _controller = StateObject(wrappedValue: controller)
        _coordinator = State(initialValue: WebCoordinator(server: server, controller: controller))
        _showKeyBar = State(initialValue: settings.keyBarDefaultOn)
        _keepAwake = State(initialValue: settings.keepAwakeDefault)
    }

    var body: some View {
        ZStack {
            WebView(server: server, controller: controller, coordinator: coordinator)
                .ignoresSafeArea(.container, edges: .bottom)

            if controller.hasFailedLoad {
                ErrorOverlay(serverName: controller.failedServerName,
                             onRetry: { controller.reload() },
                             onBack: { dismiss() })
            }

            VStack {
                HStack {
                    Spacer()
                    menuButton
                }
                Spacer()
                if showKeyBar {
                    KeyBar(controller: controller)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            AppSettings.rememberLastServer(id: server.id)
            UIApplication.shared.isIdleTimerDisabled = keepAwake
        }
        .onChange(of: keepAwake) { enabled in
            UIApplication.shared.isIdleTimerDisabled = enabled
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                SettingsView()
            }
        }
        .sheet(item: $controller.popup) { host in
            PopupSheet(host: host) {
                controller.dismissPopup()
            }
        }
        .sheet(item: $controller.shareItem) { item in
            ShareSheet(url: item.url)
        }
    }

    private var menuButton: some View {
        Menu {
            Button {
                dismiss()
            } label: {
                Label("Back to connections", systemImage: "chevron.left")
            }
            Button {
                controller.reload()
            } label: {
                Label("Reload", systemImage: "arrow.clockwise")
            }

            Divider()

            Button {
                controller.zoomStep(0.1)
            } label: {
                Label("Zoom in", systemImage: "plus.magnifyingglass")
            }
            Button {
                controller.zoomStep(-0.1)
            } label: {
                Label("Zoom out", systemImage: "minus.magnifyingglass")
            }
            Button {
                controller.resetZoom()
            } label: {
                Label("Zoom reset", systemImage: "1.magnifyingglass")
            }

            Divider()

            Button {
                showKeyBar.toggle()
            } label: {
                Label(showKeyBar ? "Hide key bar" : "Show key bar",
                      systemImage: "keyboard")
            }
            Button {
                keepAwake.toggle()
            } label: {
                Label(keepAwake ? "Keep screen awake: on" : "Keep screen awake: off",
                      systemImage: "moon.stars")
            }

            Divider()

            Button {
                var updated = server
                updated.desktopMode.toggle()
                store.update(updated)
                controller.applyContentMode(updated.desktopMode)
            } label: {
                Label(server.desktopMode ? "Mobile site" : "Desktop site",
                      systemImage: "globe")
            }
            Button {
                if let url = server.parsedURL {
                    openURL(url)
                }
            } label: {
                Label("Open in Safari", systemImage: "safari")
            }

            Divider()

            Button {
                showSettings = true
            } label: {
                Label("Settings", systemImage: "gearshape")
            }
        } label: {
            Image(systemName: "ellipsis.circle.fill")
                .font(.title2)
                .padding(10)
                .background(.thinMaterial, in: Circle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .padding(.top, 8)
        .padding(.trailing, 12)
    }
}