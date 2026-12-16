import Foundation

struct Expense: Identifiable, Codable {

    let id = UUID()

    var title: String
    var category: String
    var amount: Double
    var date: Date

}

