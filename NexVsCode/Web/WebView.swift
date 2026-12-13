import SwiftUI
import WebKit

/// The main WKWebView wrapper. Created once in makeUIView; updateUIView
/// intentionally does nothing (it is called often and must not reload).
struct WebView: UIViewRepresentable {
    let server: Server
    let controller: WebController
    let coordinator: WebCoordinator

    func makeCoordinator() -> WebCoordinator {
        coordinator
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        // Shared default store so logins persist between launches.
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences.preferredContentMode =
            server.desktopMode ? .desktop : .mobile
        // Key helper for the key bar, available in every frame.
        configuration.userContentController.addUserScript(WKUserScript(source: KeyScript.source,
                                                                      injectionTime: .atDocumentStart,
                                                                      forMainFrameOnly: false))

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.uiDelegate = context.coordinator
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsLinkPreview = false

        if let savedZoom = AppSettings.zoom(for: server.id) {
            webView.pageZoom = savedZoom
        }

        context.coordinator.mainWebView = webView
        controller.webView = webView
        controller.onZoomChanged = { value in
            AppSettings.setZoom(value, for: server.id)
        }

        if let url = server.parsedURL {
            webView.load(URLRequest(url: url))
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Intentionally empty: do not reload here.
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: WebCoordinator) {
        coordinator.detach()
    }
}