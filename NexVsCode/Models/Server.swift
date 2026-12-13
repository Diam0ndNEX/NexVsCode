import Foundation
import UIKit

struct Server: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var url: String
    var desktopMode: Bool

    init(id: UUID = UUID(), name: String, url: String, desktopMode: Bool? = nil) {
        self.id = id
        self.name = name
        self.url = url
        self.desktopMode = desktopMode ?? (UIDevice.current.userInterfaceIdiom == .pad)
    }

    /// Parsed URL, or nil when the stored text is not a valid absolute URL.
    var parsedURL: URL? {
        URL(string: url)
    }

    static func == (lhs: Server, rhs: Server) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}