import SwiftUI
import WebKit

/// Identifiable wrapper so a popup web view can drive `.sheet(item:)`.
struct PopupWebView: Identifiable {
    let id = UUID()
    let webView: WKWebView
}

/// Sheet presenting the popup web view created by `window.open` (GitHub /
/// Microsoft sign-in). A Close button dismisses and releases it.
struct PopupSheet: View {
    let host: PopupWebView
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            ExistingWebView(webView: host.webView)
                .ignoresSafeArea()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Close") { onClose() }
                    }
                }
        }
    }
}

/// Shows an already-created WKWebView inside SwiftUI.
private struct ExistingWebView: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView {
        webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}