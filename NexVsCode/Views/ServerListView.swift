import SwiftUI

/// Start screen: list of saved connections.
struct ServerListView: View {
    @EnvironmentObject var store: ServerStore
    @EnvironmentObject var settings: AppSettings
    @Environment(\.openURL) private var openURL
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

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
                } else if horizontalSizeClass == .regular {
                    // iPad: adaptive grid of connection cards.
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 12)],
                                  spacing: 12) {
                            ForEach(store.servers) { server in
                                Button {
                                    destination = server
                                } label: {
                                    ServerCard(server: server)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    contextMenuItems(for: server)
                                }
                            }
                        }
                        .padding(16)
                    }
                } else {
                    List {
                        ForEach(store.servers) { server in
                            Button {
                                destination = server
                            } label: {
                                ServerRow(server: server)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                contextMenuItems(for: server)
                            }
                        }
                        .onDelete { store.delete(at: $0) }
                        .onMove { store.move(from: $0, to: $1) }
                    }
                    .listStyle(.insetGrouped)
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
                .presentationDetents([.medium, .large])
            }
            .sheet(item: $editingServer) { server in
                NavigationStack {
                    ServerEditView(store: store, existing: server)
                }
                .presentationDetents([.medium, .large])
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

    /// Shared context menu for list rows (iPhone) and grid cards (iPad).
    @ViewBuilder
    private func contextMenuItems(for server: Server) -> some View {
        Button("Edit") { editingServer = server }
        Button("Open in Safari") {
            if let url = server.parsedURL { openURL(url) }
        }
        Button("Delete", role: .destructive) { store.delete(server) }
    }
}

/// One row in the iPhone list: icon, name, URL, disclosure chevron.
private struct ServerRow: View {
    let server: Server

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "terminal.fill")
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 36, height: 36)
                .background(.tint.opacity(0.15),
                            in: RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 2) {
                Text(server.name)
                    .font(.headline)
                Text(server.url)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

/// One card in the iPad grid.
private struct ServerCard: View {
    let server: Server

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "terminal.fill")
                    .font(.title3)
                    .foregroundStyle(.tint)
                    .frame(width: 38, height: 38)
                    .background(.tint.opacity(0.15),
                                in: RoundedRectangle(cornerRadius: 9))
                Text(server.name)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
            }
            Text(server.url)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(.quaternary, lineWidth: 1)
        )
        .contentShape(Rectangle())
    }
}