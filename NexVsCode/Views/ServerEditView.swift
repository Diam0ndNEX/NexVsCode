import SwiftUI
import UIKit

/// Add/edit form. Two modes: a VS Code tunnel machine name (fills
/// https://vscode.dev/tunnel/<name>) or a free http(s) URL.
struct ServerEditView: View {
    @Environment(\.dismiss) private var dismiss

    let store: ServerStore
    let existing: Server?

    @State private var name: String
    @State private var useTunnel: Bool
    @State private var tunnelName: String
    @State private var urlString: String
    @State private var desktopMode: Bool
    @State private var errorMessage: String?

    init(store: ServerStore, existing: Server?) {
        self.store = store
        self.existing = existing
        _name = State(initialValue: existing?.name ?? "")
        _desktopMode = State(initialValue:
            existing?.desktopMode ?? (UIDevice.current.userInterfaceIdiom == .pad))
        if let existing, existing.url.hasPrefix("https://vscode.dev/tunnel/") {
            _useTunnel = State(initialValue: true)
            _tunnelName = State(initialValue:
                String(existing.url.dropFirst("https://vscode.dev/tunnel/".count)))
            _urlString = State(initialValue: existing.url)
        } else {
            _useTunnel = State(initialValue: existing == nil)
            _tunnelName = State(initialValue: "")
            _urlString = State(initialValue: existing?.url ?? "https://vscode.dev")
        }
    }

    var body: some View {
        Form {
            Section("Name") {
                TextField("Connection name", text: $name)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            Section("Address") {
                Picker("Type", selection: $useTunnel) {
                    Text("Tunnel machine").tag(true)
                    Text("Free URL").tag(false)
                }
                .pickerStyle(.segmented)
                if useTunnel {
                    TextField("Tunnel machine name", text: $tunnelName)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                } else {
                    TextField("https://...", text: $urlString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                }
            }
            Section {
                Toggle("Desktop site", isOn: $desktopMode)
            } footer: {
                Text("Desktop mode shows the full VS Code web layout.")
            }
            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .font(.callout)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(existing == nil ? "Add connection" : "Edit connection")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(saveDisabled)
            }
        }
    }

    /// Save is enabled when a name exists, or in tunnel mode when the machine
    /// name exists (the machine name then becomes the connection name).
    private var saveDisabled: Bool {
        if !name.trimmingCharacters(in: .whitespaces).isEmpty { return false }
        return !(useTunnel && !tunnelName.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let finalURL: String
        var finalName = trimmedName
        if useTunnel {
            let machine = tunnelName.trimmingCharacters(in: .whitespaces)
            guard !machine.isEmpty else {
                errorMessage = "Enter the tunnel machine name."
                return
            }
            finalURL = "https://vscode.dev/tunnel/\(machine)"
            if finalName.isEmpty { finalName = machine }
        } else {
            let candidate = urlString.trimmingCharacters(in: .whitespaces)
            guard let url = URL(string: candidate),
                  let scheme = url.scheme,
                  scheme == "http" || scheme == "https",
                  url.host != nil else {
                errorMessage = "Enter a valid http or https URL."
                return
            }
            finalURL = candidate
        }

        if let existing {
            var updated = existing
            updated.name = finalName
            updated.url = finalURL
            updated.desktopMode = desktopMode
            store.update(updated)
        } else {
            store.add(Server(name: finalName, url: finalURL, desktopMode: desktopMode))
        }
        dismiss()
    }
}