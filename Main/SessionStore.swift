import Foundation
import Combine

/// Observable store that owns the list of saved vocal sessions.
@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var sessions: [SessionModel] = []

    // MARK: - Persistence helpers

    private static let saveKey = "VH_Sessions_v1"

    init() {
        load()
    }

    func add(_ session: SessionModel) {
        sessions.insert(session, at: 0)
        persist()
    }

    func remove(id: UUID) {
        sessions.removeAll { $0.id == id }
        persist()
    }

    func update(_ session: SessionModel) {
        if let idx = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[idx] = session
            persist()
        }
    }

    // MARK: - Private

    private func persist() {
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: Self.saveKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.saveKey),
              let saved = try? JSONDecoder().decode([SessionModel].self, from: data)
        else { return }
        sessions = saved
    }
}
