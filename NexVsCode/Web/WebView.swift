import SwiftUI
import WebKit

/// M1 placeholder: full-screen web view loading vscode.dev.
/// Replaced in M2 by the full web view stack (WebCoordinator, controller, etc.).
struct WebViewContainer: View {
    var body: some View {
        MinimalWebView(url: URL(string: "https://vscode.dev")!)
            .ignoresSafeArea()
    }
}

struct MinimalWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Intentionally empty: the view is created once and must not reload here.
    }
}