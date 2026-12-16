import Foundation
import Combine

final class DreamManager: ObservableObject {
    @Published private(set) var goals: [DreamGoal] = []
    @Published private(set) var error: String?
    private let key: String
    init(userID: UUID) {
        key = "SavedDreams_\(userID.uuidString)"
        if let data = UserDefaults.standard.data(forKey: key) {
            do { goals = try JSONDecoder().decode([DreamGoal].self, from: data) }
            catch { self.error = "Saved goals could not be loaded. Your stored data has not been overwritten." }
        }
    }
    private func commit(_ next: [DreamGoal]) -> Bool {
        guard error == nil else { return false }
        do {
            let data = try JSONEncoder().encode(next)
            UserDefaults.standard.set(data, forKey: key)
            goals = next
            return true
        } catch { self.error = "Could not save goals."; return false }
    }
    func create(title: String, target: Int64, deadline: Date) -> Bool {
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= 100, target > 0, target <= 100000000000, Calendar.current.startOfDay(for: deadline) >= Calendar.current.startOfDay(for: Date()) else { return false }
        return commit(goals + [DreamGoal(title: name, target: target, deadline: deadline)])
    }
    func record(id: UUID, cents: Int64, withdrawal: Bool) -> Bool {
        guard cents > 0, cents <= 100000000000, let i = goals.firstIndex(where: { $0.id == id }) else { return false }
        guard withdrawal ? cents <= goals[i].saved : goals[i].saved <= 100000000000 - cents else { return false }
        var next = goals
        next[i].contributions.append(DreamContribution(cents: withdrawal ? -cents : cents, date: Date()))
        return commit(next)
    }
    func delete(id: UUID) -> Bool { commit(goals.filter { $0.id != id }) }
}
