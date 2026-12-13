import SwiftUI
import WebKit

/// App settings screen (completed in M5 with downloads info).
struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @State private var confirmClearData = false

    var body: some View {
        Form {
            Section("Start") {
                Toggle("Open last connection on start", isOn: $settings.openLastOnStart)
            }
            Section("Browser") {
                Toggle("Key bar on by default", isOn: $settings.keyBarDefaultOn)
                Toggle("Keep screen awake by default", isOn: $settings.keepAwakeDefault)
            }
            Section("Website data") {
                Button("Clear website data", role: .destructive) {
                    confirmClearData = true
                }
            }
            Section("About") {
                LabeledContent("Version", value: appVersion)
            }
        }
        .navigationTitle("Settings")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
        .confirmationDialog("Log out of all sites? This removes cookies and website data.",
                            isPresented: $confirmClearData) {
            Button("Clear", role: .destructive) { clearWebsiteData() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func clearWebsiteData() {
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        WKWebsiteDataStore.default().removeData(ofTypes: types,
                                                modifiedSince: .distantPast) {
            // Data removed; next page load starts logged out.
        }
    }
}