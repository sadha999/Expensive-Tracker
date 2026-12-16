import SwiftUI

struct AddExpenseView: View {

    @EnvironmentObject var expenseManager: ExpenseManager
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var amount = ""
    @State private var selectedCategory = "Food"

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

    var body: some View {

        NavigationStack {

            Form {

                Section("Expense Details") {

                    TextField("Expense Title", text: $title)

                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)

                    Picker("Category", selection: $selectedCategory) {

                        ForEach(categories, id: \.self) { category in
                            Text(category)
                        }

                    }

                }

                Section {

                    Button("Save Expense") {

                        guard let value = Double(amount),
                              !title.isEmpty else {
                            return
                        }

                        expenseManager.addExpense(
                            title: title,
                            category: selectedCategory,
                            amount: value
                        )

                        dismiss()

                    }

                }

            }
            .navigationTitle("Add Expense")

        }

    }
}

#Preview {
    AddExpenseView()
        .environmentObject(ExpenseManager())
}
