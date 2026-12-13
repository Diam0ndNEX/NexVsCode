import Foundation

/// Owns the saved list of servers. Persisted as JSON in UserDefaults under "servers.v1".
final class ServerStore: ObservableObject {
    @Published var servers: [Server] = []

    private static let defaultsKey = "servers.v1"

    init() {
        load()
        if servers.isEmpty {
            servers = [Server(name: "vscode.dev", url: "https://vscode.dev")]
            save()
        }
    }

    // MARK: - Persistence

    func save() {
        if let data = try? JSONEncoder().encode(servers) {
            UserDefaults.standard.set(data, forKey: Self.defaultsKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.defaultsKey),
              let decoded = try? JSONDecoder().decode([Server].self, from: data) else {
            servers = []
            return
        }
        servers = decoded
    }

    // MARK: - Mutations

    func add(_ server: Server) {
        servers.append(server)
        save()
    }

    func update(_ server: Server) {
        guard let index = servers.firstIndex(where: { $0.id == server.id }) else { return }
        servers[index] = server
        save()
    }

    func delete(at offsets: IndexSet) {
        servers.remove(atOffsets: offsets)
        save()
    }

    func delete(_ server: Server) {
        servers.removeAll { $0.id == server.id }
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        servers.move(fromOffsets: source, toOffset: destination)
        save()
    }
}