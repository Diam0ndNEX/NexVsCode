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

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        guard webView === mainWebView else { return } // popup errors stay behind the sheet
        handle(error)
    }

    func webView(_ webView: WKWebView,
                 didFailProvisionalNavigation navigation: WKNavigation!,
                 withError error: Error) {
        guard webView === mainWebView else { return }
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
        if !navigationResponse.canShowMIMEType {
            // File download (or <a download> link): save it and offer sharing.
            DownloadHandler.handle(navigationResponse, on: controller)
            decisionHandler(.download)
            return
        }
        decisionHandler(.allow)
    }

    // MARK: - Login popups (window.open)

    /// Strong reference to the popup so it survives until closed.
    private var popupWebView: WKWebView?

    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        let request = navigationAction.request

        // Login popups and blank window.open() get a dedicated web view that
        // REUSES the passed configuration (required for shared data store).
        if isLoginRequest(request) || request.url?.host == nil {
            let popup = WKWebView(frame: webView.bounds, configuration: configuration)
            popup.uiDelegate = self
            popup.navigationDelegate = self
            popupWebView = popup
            controller.showPopup(popup)
            if let url = request.url, url.host != nil {
                popup.load(URLRequest(url: url))
            }
            return popup
        }

        // Plain target=_blank link (not a login popup): open in the same view.
        return nil
    }

    private func isLoginRequest(_ request: URLRequest) -> Bool {
        guard let host = request.url?.host?.lowercased() else { return false }
        return host.contains("github.com")
            || host.contains("github.io")
            || host.contains("microsoftonline.com")
            || host.contains("live.com")
            || host.contains("login.")
            || host.contains("aka.ms")
    }

    func webViewDidClose(_ webView: WKWebView) {
        if webView === popupWebView {
            popupWebView = nil
        }
        controller.dismissPopup()
    }

    // MARK: - JavaScript dialogs (VS Code uses confirm dialogs)

    func webView(_ webView: WKWebView,
                 runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping () -> Void) {
        let alert = UIAlertController(title: nil, message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completionHandler()
        })
        present(alert, on: webView, fallback: completionHandler)
    }

    func webView(_ webView: WKWebView,
                 runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: nil, message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            completionHandler(false)
        })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completionHandler(true)
        })
        present(alert, on: webView, fallback: { completionHandler(false) })
    }

    func webView(_ webView: WKWebView,
                 runJavaScriptTextInputPanelWithPrompt prompt: String,
                 defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping (String?) -> Void) {
        let alert = UIAlertController(title: nil, message: prompt,
                                      preferredStyle: .alert)
        alert.addTextField { $0.text = defaultText }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            completionHandler(nil)
        })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completionHandler(alert.textFields?.first?.text)
        })
        present(alert, on: webView, fallback: { completionHandler(defaultText) })
    }

    /// Presents on the top-most view controller of the web view's window.
    /// Every path calls the fallback exactly once when nothing can present.
    private func present(_ alert: UIAlertController, on webView: WKWebView,
                         fallback: @escaping () -> Void) {
        var topViewController = webView.window?.rootViewController
        while let presented = topViewController?.presentedViewController {
            topViewController = presented
        }
        guard let topViewController else {
            fallback()
            return
        }
        topViewController.present(alert, animated: true)
    }
}