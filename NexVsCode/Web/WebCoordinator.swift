import WebKit

/// WKNavigationDelegate / WKUIDelegate for the main web view.
/// Created by BrowserScreen and handed to the WebView representable, so the
/// popup sheet (M3) and content-mode switching can reach it.
final class WebCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
    let server: Server
    let controller: WebController
    weak var mainWebView: WKWebView?

    init(server: Server, controller: WebController) {
        self.server = server
        self.controller = controller
    }

    func detach() {
        controller.webView = nil
        mainWebView = nil
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        controller.markLoaded()
    }

    func webView(_ webView: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: Error) {
        handle(error)
    }

    func webView(_ webView: WKWebView,
                 didFailProvisionalNavigation navigation: WKNavigation!,
                 withError error: Error) {
        handle(error)
    }

    private func handle(_ error: Error) {
        let nsError = error as NSError
        // -999 (cancelled) is normal during redirects: never show the overlay.
        guard nsError.code != NSURLErrorCancelled else { return }
        controller.markFailure(serverName: server.name)
    }

    /// Allow all navigations: GitHub and Microsoft login pages must open inside the app.
    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationResponse: WKNavigationResponse,
                 decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(.allow)
    }
}