import SwiftUI

/// Start screen: list of saved connections.
struct ServerListView: View {
    @EnvironmentObject var store: ServerStore
    @EnvironmentObject var settings: AppSettings
    @Environment(\.openURL) private var openURL

    @State private var destination: Server?
    @State private var showAdd = false
    @State private var editingServer: Server?
    @State private var didAutoOpen = false

    var body: some View {
        NavigationStack {
            Group {
                if store.servers.isEmpty {
                    ContentUnavailableView(
                        "No connections",
                        systemImage: "network",
                        description: Text("Tap + to add a VS Code tunnel or any web URL.")
                    )
                } else {
                    List {
                        ForEach(store.servers) { server in
                            Button {
                                destination = server
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(server.name)
                                        .font(.headline)
                                    Text(server.url)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button("Edit") { editingServer = server }
                                Button("Open in Safari") {
                                    if let url = server.parsedURL { openURL(url) }
                                }
                            }
                        }
                        .onDelete { store.delete(at: $0) }
                        .onMove { store.move(from: $0, to: $1) }
                    }
                }
            }
            .navigationTitle("Connections")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .navigationDestination(item: $destination) { server in
                BrowserScreen(server: server, settings: settings)
            }
            .sheet(isPresented: $showAdd) {
                NavigationStack {
                    ServerEditView(store: store, existing: nil)
                }
            }
            .sheet(item: $editingServer) { server in
                NavigationStack {
                    ServerEditView(store: store, existing: server)
                }
            }
            .onAppear {
                autoOpenLast()
            }
        }
    }

    /// Opens the last connection once on start, when the setting is on.
    private func autoOpenLast() {
        guard !didAutoOpen, settings.openLastOnStart else { return }
        didAutoOpen = true
        guard let lastID = AppSettings.lastServerID(),
              let server = store.servers.first(where: { $0.id == lastID }) else { return }
        destination = server
    }
}