import Foundation
import CoreGraphics

/// User preferences persisted in UserDefaults.
final class AppSettings: ObservableObject {
    @Published var openLastOnStart: Bool {
        didSet { UserDefaults.standard.set(openLastOnStart, forKey: Self.keys.openLast) }
    }
    @Published var keyBarDefaultOn: Bool {
        didSet { UserDefaults.standard.set(keyBarDefaultOn, forKey: Self.keys.keyBar) }
    }
    @Published var keepAwakeDefault: Bool {
        didSet { UserDefaults.standard.set(keepAwakeDefault, forKey: Self.keys.keepAwake) }
    }

    private enum keys {
        static let openLast = "settings.openLastOnStart"
        static let keyBar = "settings.keyBarDefaultOn"
        static let keepAwake = "settings.keepAwakeDefault"
    }

    init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: keys.openLast) == nil {
            defaults.set(true, forKey: keys.openLast)
        }
        if defaults.object(forKey: keys.keyBar) == nil {
            defaults.set(true, forKey: keys.keyBar)
        }
        if defaults.object(forKey: keys.keepAwake) == nil {
            defaults.set(true, forKey: keys.keepAwake)
        }
        openLastOnStart = defaults.bool(forKey: keys.openLast)
        keyBarDefaultOn = defaults.bool(forKey: keys.keyBar)
        keepAwakeDefault = defaults.bool(forKey: keys.keepAwake)
    }

    /// Remembers the last opened server id (used by "Open last connection on start").
    static func rememberLastServer(id: UUID?) {
        if let id {
            UserDefaults.standard.set(id.uuidString, forKey: "lastServer.id")
        } else {
            UserDefaults.standard.removeObject(forKey: "lastServer.id")
        }
    }

    static func lastServerID() -> UUID? {
        guard let string = UserDefaults.standard.string(forKey: "lastServer.id") else { return nil }
        return UUID(uuidString: string)
    }

    /// Per-server zoom, persisted.
    static func zoom(for id: UUID) -> CGFloat? {
        let value = UserDefaults.standard.double(forKey: "zoom.\(id.uuidString)")
        return value > 0 ? CGFloat(value) : nil
    }

    static func setZoom(_ zoom: CGFloat, for id: UUID) {
        UserDefaults.standard.set(Double(zoom), forKey: "zoom.\(id.uuidString)")
    }
}