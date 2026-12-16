import SwiftUI
import UIKit

struct DreamsView: View {
    @EnvironmentObject var authManager: AuthManager
    var body: some View {
        if let user = authManager.currentUser {
            DreamAccountView(userID: user.id).id(user.id)
        } else { Text("Sign in to manage your dreams.") }
    }
}

private struct DreamAccountView: View {
    @StateObject private var manager: DreamManager
    @State private var sheet: DreamSheet?
    @State private var deleteID: UUID?
    @State private var celebrate = false
    @State private var failure = false
    private let forest = Color(red: 0.06, green: 0.30, blue: 0.21)
    init(userID: UUID) { _manager = StateObject(wrappedValue: DreamManager(userID: userID)) }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Save today. Achieve tomorrow.").foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 10) {
                    Label("Total dream savings", systemImage: "target").font(.headline)
                    Text(dreamMoney(manager.goals.reduce(0) { $0 + $1.saved })).font(.largeTitle.bold()).minimumScaleFactor(0.5)
                    Text("\(manager.goals.filter { $0.remaining > 0 }.count) active · \(manager.goals.filter { $0.remaining == 0 }.count) completed").font(.subheadline)
                }.foregroundStyle(.white).frame(maxWidth: .infinity, alignment: .leading).padding(22)
                    .background(LinearGradient(colors: [forest, .green], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 24))
                Button { sheet = .create } label: { Label("Create a dream", systemImage: "plus.circle.fill").frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).tint(.green)
                if let error = manager.error { Text(error).foregroundStyle(.red) }
                if manager.goals.isEmpty { ContentUnavailableView("Your dreams start here", systemImage: "sparkles", description: Text("Create a goal and track your savings at your own pace.")) }
                ForEach(manager.goals) { goal in goalCard(goal) }
                Text("Savings are recorded locally, not transferred or counted as expenses.").font(.caption).foregroundStyle(.secondary)
            }.padding()
        }.background(Color(uiColor: .systemGroupedBackground)).navigationTitle("My Dreams")
            .sheet(item: $sheet) { item in
                DreamEntrySheet(item: item, manager: manager) { completed in
                    if completed { UINotificationFeedbackGenerator().notificationOccurred(.success); celebrate = true }
                }
            }
            .alert("Dream achieved!", isPresented: $celebrate) { Button("Wonderful!", role: .cancel) {} } message: { Text("You reached your savings target. Congratulations!") }
            .confirmationDialog("Delete this dream and its history?", isPresented: Binding(get: { deleteID != nil }, set: { if !$0 { deleteID = nil } }), titleVisibility: .visible) {
                Button("Delete dream", role: .destructive) { if let id = deleteID { failure = !manager.delete(id: id) }; deleteID = nil }
                Button("Cancel", role: .cancel) { deleteID = nil }
            }
            .alert("Could not delete goal", isPresented: $failure) { Button("OK", role: .cancel) {} }
    }
    private func goalCard(_ goal: DreamGoal) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: goal.remaining == 0 ? "checkmark.seal.fill" : "target").font(.title).foregroundStyle(.green)
                Text(goal.title).font(.title2.bold())
                Spacer()
                Menu { Button("Delete dream", systemImage: "trash", role: .destructive) { deleteID = goal.id } } label: { Image(systemName: "ellipsis.circle").font(.title2) }
            }
            Text("Target date: \(goal.deadline.formatted(date: .abbreviated, time: .omitted))").font(.caption).foregroundStyle(.secondary)
            Text(dreamMoney(goal.saved)).font(.title.bold()).foregroundStyle(.green)
            Text("of \(dreamMoney(goal.target))").foregroundStyle(.secondary)
            ProgressView(value: goal.progress).tint(.green)
            HStack { Text(goal.progress.formatted(.percent.precision(.fractionLength(2)))); Spacer(); Text("\(dreamMoney(goal.remaining)) left") }.font(.caption)
            if goal.remaining == 0 { Label("Dream achieved!", systemImage: "party.popper.fill").foregroundStyle(.green).font(.headline) }
            else if goal.daysLeft() == 0 { Text("Target date passed. Remaining savings are due.").foregroundStyle(.orange) }
            else {
                HStack(alignment: .top) {
                    metric("Daily savings", goal.daily)
                    metric("Monthly estimate", goal.daily * 30)
                }
                Text("\(goal.daysLeft()) days remaining, including today").font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Button { sheet = .movement(goal.id, false) } label: { Label("Add savings", systemImage: "plus.circle").frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).tint(.green)
                Button { sheet = .movement(goal.id, true) } label: { Text("Withdraw").frame(maxWidth: .infinity) }.buttonStyle(.bordered).tint(.green).disabled(goal.saved == 0)
            }.font(.subheadline)
            DisclosureGroup("Contribution history (\(goal.contributions.count))") {
                if goal.contributions.isEmpty { Text("No contributions yet.").font(.caption).foregroundStyle(.secondary) }
                ForEach(Array(goal.contributions.reversed())) { entry in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(entry.cents > 0 ? "Savings added" : "Withdrawal")
                            Text(entry.date.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text((entry.cents > 0 ? "+" : "−") + dreamMoney(abs(entry.cents))).foregroundStyle(entry.cents > 0 ? Color.green : Color.orange)
                    }.font(.subheadline).padding(.vertical, 5)
                }
            }.tint(.green)
        }.padding(18).background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
    }
    private func metric(_ title: String, _ amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(amount.formatted(.currency(code: "INR").locale(Locale(identifier: "en_IN")))).font(.headline).minimumScaleFactor(0.5)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(12).background(Color.green.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
    }
}

private enum DreamSheet: Identifiable {
    case create, movement(UUID, Bool)
    var id: String { switch self { case .create: return "create"; case let .movement(id, withdraw): return "\(id)-\(withdraw)" } }
}

private struct DreamEntrySheet: View {
    let item: DreamSheet
    @ObservedObject var manager: DreamManager
    let onSaved: (Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amount = ""
    @State private var deadline = Calendar.current.date(byAdding: .month, value: 10, to: Date()) ?? Date()
    @State private var error = ""
    var heading: String { switch item { case .create: return "New dream"; case let .movement(_, withdraw): return withdraw ? "Withdraw savings" : "Add savings" } }
    var body: some View {
        NavigationStack {
            Form {
                if case .create = item {
                    TextField("Dream name", text: $title)
                    DatePicker("Target date", selection: $deadline, in: Calendar.current.startOfDay(for: Date())..., displayedComponents: .date)
                }
                TextField("Amount (₹)", text: $amount).keyboardType(.decimalPad)
                if !error.isEmpty { Text(error).foregroundStyle(.red) }
            }.navigationTitle(heading).navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("Save", action: save).fontWeight(.semibold) }
                }
        }
    }
    private func save() {
        guard let cents = dreamCents(amount) else { error = "Enter a positive amount with up to two decimal places."; return }
        var completed = false
        let ok: Bool
        switch item {
        case .create: ok = manager.create(title: title, target: cents, deadline: deadline)
        case let .movement(id, withdraw):
            let before = manager.goals.first { $0.id == id }?.remaining ?? 0
            ok = manager.record(id: id, cents: cents, withdrawal: withdraw)
            completed = ok && before > 0 && manager.goals.first { $0.id == id }?.remaining == 0
        }
        guard ok else { error = manager.error ?? "Check the name, amount or available savings."; return }
        dismiss(); onSaved(completed)
    }
}
