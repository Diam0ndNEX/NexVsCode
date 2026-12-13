import WebKit
import CoreGraphics

/// Small controller that SwiftUI buttons use to talk to the web view
/// without holding the view hierarchy. The representable registers the view here.
final class WebController: ObservableObject {
    weak var webView: WKWebView?

    /// Called after every zoom change so the value can be saved per server.
    var onZoomChanged: ((CGFloat) -> Void)?

    @Published private(set) var hasFailedLoad = false
    @Published private(set) var failedServerName = ""

    /// Set by the coordinator when window.open creates a login popup.
    @Published var popup: PopupWebView?

    /// Set when a download finished, so the share sheet can be shown.
    @Published var shareItem: ShareItem?

    func share(url: URL) {
        shareItem = ShareItem(url: url)
    }

    func showPopup(_ webView: WKWebView) {
        popup = PopupWebView(webView: webView)
    }

    func dismissPopup() {
        popup = nil
    }

    func reload() {
        webView?.reload()
    }

    /// Zoom in/out in steps of 0.1 between 0.5 and 2.0.
    func zoomStep(_ delta: CGFloat) {
        guard let webView else { return }
        let next = min(2.0, max(0.5, (webView.pageZoom + delta).rounded(toPlace: 1)))
        webView.pageZoom = next
        onZoomChanged?(webView.pageZoom)
    }

    func resetZoom() {
        guard let webView else { return }
        webView.pageZoom = 1.0
        onZoomChanged?(webView.pageZoom)
    }

    /// Switch desktop/mobile content mode and reload (server setting change).
    func applyContentMode(_ desktop: Bool) {
        guard let webView else { return }
        webView.configuration.defaultWebpagePreferences.preferredContentMode =
            desktop ? .desktop : .mobile
        webView.reload()
    }

    /// Refocus whatever element had focus, so key bar buttons do not steal it.
    func refocus() {
        webView?.evaluateJavaScript("document.activeElement && document.activeElement.focus()",
                                     completionHandler: nil)
    }

    /// Sends one key (or shortcut) to the page via the injected KeyScript.
    func sendKey(key: String, code: String, keyCode: Int,
                 ctrl: Bool = false, alt: Bool = false, shift: Bool = false,
                 primary: Bool = false) {
        guard let webView else { return }
        let function = primary ? "__nexPrimary" : "__nexKey"
        let js = "window.\(function)(\(KeyScript.jsString(key)), \(KeyScript.jsString(code)), \(keyCode), \(ctrl), \(alt), \(shift))"
        webView.evaluateJavaScript(js, completionHandler: nil)
        refocus()
    }

    func markFailure(serverName: String) {
        hasFailedLoad = true
        failedServerName = serverName
    }

    func markLoaded() {
        hasFailedLoad = false
    }
}

private extension CGFloat {
    func rounded(toPlace places: Int) -> CGFloat {
        let factor = pow(10.0, CGFloat(places))
        return (self * factor).rounded() / factor
    }
}