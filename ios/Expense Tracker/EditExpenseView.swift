import SwiftUI

struct EditExpenseView: View {

    @EnvironmentObject var expenseManager: ExpenseManager
    @Environment(\.dismiss) var dismiss

    let expense: Expense

    @State private var title: String
    @State private var amount: String
    @State private var category: String

    let categories = [
        "Food",
        "Transport",
        "Shopping",
        "Bills",
        "Health",
        "Entertainment",
        "Education",
        "Other"
    ]

    init(expense: Expense) {
        self.expense = expense

        _title = State(initialValue: expense.title)
        _amount = State(initialValue: "\(Int(expense.amount))")
        _category = State(initialValue: expense.category)
    }

    var body: some View {

        Form {

            Section("Expense Details") {

                TextField("Title", text: $title)

                TextField("Amount", text: $amount)
                    .keyboardType(.decimalPad)

                Picker("Category", selection: $category) {

                    ForEach(categories, id: \.self) { item in
                        Text(item)
                    }

                }

            }

            Section {

                Button("Save Changes") {

                    guard let value = Double(amount),
                          !title.isEmpty else {
                        return
                    }

                    expenseManager.updateExpense(
                        expense: expense,
                        title: title,
                        category: category,
                        amount: value
                    )

                    dismiss()

                }

            }

        }
        .navigationTitle("Edit Expense")

    }

}

#Preview {
    NavigationStack {
        EditExpenseView(
            expense: Expense(
                title: "Coffee",
                category: "Food",
                amount: 250,
                date: Date()
            )
        )
        .environmentObject(ExpenseManager())
    }
}
