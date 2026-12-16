import Foundation

struct DreamContribution: Identifiable, Codable {
    var id = UUID()
    let cents: Int64
    let date: Date
}

struct DreamGoal: Identifiable, Codable {
    var id = UUID()
    let title: String
    let target: Int64
    let deadline: Date
    var contributions: [DreamContribution] = []
    var saved: Int64 { contributions.reduce(0) { $0 + $1.cents } }
    var remaining: Int64 { max(0, target - saved) }
    var progress: Double { min(1, Double(saved) / Double(target)) }
    func daysLeft(now: Date = Date()) -> Int {
        let cal = Calendar.current
        return max(0, cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: deadline)).day ?? 0) + (cal.startOfDay(for: deadline) >= cal.startOfDay(for: now) ? 1 : 0)
    }
    var daily: Double { Double(remaining) / 100 / Double(max(1, daysLeft())) }
}

func dreamCents(_ text: String) -> Int64? {
    let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard clean.range(of: #"^[0-9]+(\.[0-9]{1,2})?$"#, options: .regularExpression) != nil,
          let amount = Decimal(string: clean, locale: Locale(identifier: "en_US_POSIX")), amount > 0, amount <= 1000000000 else { return nil }
    return NSDecimalNumber(decimal: amount * 100).int64Value
}

func dreamMoney(_ cents: Int64) -> String {
    (Double(cents) / 100).formatted(.currency(code: "INR").locale(Locale(identifier: "en_IN")))
}
