import SwiftUI
import WebKit
import UIKit

/// One completed download waiting to be shared.
struct ShareItem: Identifiable {
    let id = UUID()
    let url: URL
}

/// Share sheet for a downloaded file. The file also shows up in the Files app
/// (UIFileSharingEnabled + LSSupportsOpeningDocumentsInPlace in project.yml).
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController,
                                context: Context) {}
}

/// Starts a download for responses that cannot be shown in the web view
/// (and for `<a download>` links, which report canShowMIMEType == false).
/// Saves into the app's Documents folder, then offers the share sheet.
enum DownloadHandler {
    static func handle(_ navigationResponse: WKNavigationResponse,
                       on controller: WebController) {
        navigationResponse.response.download(with: .documentDirectory) { result in
            if case .success(let fileURL) = result {
                DispatchQueue.main.async {
                    controller.share(url: fileURL)
                }
            }
        }
    }
}