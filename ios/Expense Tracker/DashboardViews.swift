import SwiftUI

struct DashboardView: View {
    
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var expenseManager: ExpenseManager
    @State private var expandedExpenseID: UUID?

    // MARK: - Greeting

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())

        if hour < 12 {
            return "🌅 Good Morning"
        } else if hour < 17 {
            return "☀️ Good Afternoon"
        } else {
            return "🌙 Good Evening"
        }
    }
    
    func iconForExpense(title: String, category: String) -> String {

        let lowerTitle = title.lowercased()

        if lowerTitle.contains("coffee") {
            return "cup.and.saucer.fill"
        }
        if lowerTitle.contains("fuel") || lowerTitle.contains("petrol") {
            return "fuelpump.fill"
        }

        if lowerTitle.contains("grocer") {
            return "cart.fill"
        }

        switch category {

        case "Food", "Dining":
            return "fork.knife.circle.fill"

        case "Transport":
            return "car.fill"

        case "Shopping":
            return "cart.fill"

        case "Health":
            return "cross.case.fill"

        case "Entertainment":
            return "tv.fill"

        case "Bills":
            return "creditcard.fill"

        case "Education":
            return "book.fill"

        default:
            return "creditcard.fill"
        }
    }

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 25) {

                // Greeting

                VStack(alignment: .leading, spacing: 5) {

                    Text(greeting)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Welcome Back 👋")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
               

                // MARK: Budget Summary Card

                VStack(alignment: .leading, spacing: 20) {

                    Label("Monthly Budget", systemImage: "wallet.pass.fill")
                        .font(.headline)
                        .foregroundColor(.white)

                    Text("₹\(Int(expenseManager.monthlyBudget))")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)

                    HStack(spacing: 15) {

                        VStack(alignment: .leading, spacing: 6) {

                            Text("Spent")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))

                            Text("₹\(Int(expenseManager.totalSpent))")
                                .font(.headline)
                                .foregroundColor(.white)

                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white.opacity(0.18))
                        .cornerRadius(15)

                        VStack(alignment: .leading, spacing: 6) {

                            Text("Remaining")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))

                            Text("₹\(Int(expenseManager.remainingBudget))")
                                .font(.headline)
                                .foregroundColor(.white)

                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white.opacity(0.18))
                        .cornerRadius(15)

                    }

                    VStack(alignment: .leading, spacing: 8) {

                        ProgressView(value: expenseManager.budgetProgress)
                            .tint(.white)
                            .scaleEffect(x: 1, y: 2)

                        Text("\(Int(expenseManager.budgetProgress * 100))% of budget used")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))

                    }

                }
                .padding()
                .background(
                    LinearGradient(
                        colors: [.green, .mint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(25)
                .shadow(radius: 8)


                // MARK: Add Expense Button

                NavigationLink {

                    AddExpenseView()

                } label: {

                    HStack {

                        Image(systemName: "plus.circle.fill")
                            .font(.title2)

                        Text("Add Expense")
                            .font(.headline)

                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(16)
                }

                // MARK: Recent Expenses

                VStack(alignment: .leading, spacing: 15) {

                    Text("Recent Expenses")
                        .font(.title2)
                        .fontWeight(.bold)

                    List {

                        ForEach(expenseManager.expenses) { expense in
                            
                            VStack(spacing: 0) {

                                ExpenseRowView(
                                    icon: iconForExpense(
                                        title: expense.title,
                                        category: expense.category
                                    ),
                                    title: expense.title,
                                    category: expense.category,
                                    amount: expense.amount,
                                    date: expense.date,
                                    isExpanded: expandedExpenseID == expense.id
                                )
                                
                                if expandedExpenseID == expense.id {

                                    VStack(alignment: .leading, spacing: 12) {

                                        Divider()

                                        HStack {
                                            Text("Category")
                                                .foregroundColor(.secondary)

                                            Spacer()

                                            Text(expense.category)
                                                .fontWeight(.medium)
                                        }

                                        HStack {
                                            Text("Date")
                                                .foregroundColor(.secondary)

                                            Spacer()

                                            Text(
                                                expense.date.formatted(
                                                    date: .abbreviated,
                                                    time: .omitted
                                                )
                                            )
                                        }

                                        HStack {
                                            Text("Time")
                                                .foregroundColor(.secondary)

                                            Spacer()

                                            Text(
                                                expense.date.formatted(
                                                    date: .omitted,
                                                    time: .shortened
                                                )
                                            )
                                        }

                                        HStack {
                                            Text("Amount")
                                                .foregroundColor(.secondary)

                                            Spacer()

                                            Text("₹\(Int(expense.amount))")
                                                .fontWeight(.bold)
                                                .foregroundColor(.green)
                                        }

                                    }
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(18)
                                    .transition(.opacity.combined(with: .move(edge: .top)))

                                }

                            }
                            .contentShape(Rectangle())
                            .onTapGesture {

                                withAnimation(.spring()) {

                                    if expandedExpenseID == expense.id {
                                        expandedExpenseID = nil
                                    } else {
                                        expandedExpenseID = expense.id
                                    }

                                }

                            }
                            .swipeActions(edge: .trailing) {
                                
                                Button(role: .destructive) {
                                    
                                    if let index = expenseManager.expenses.firstIndex(where: { $0.id == expense.id }) {
                                        expenseManager.deleteExpense(expense)
                                    }
                                    
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                
                            }
                            
                            .swipeActions(edge: .leading) {
                                
                                NavigationLink {

                                    EditExpenseView(expense: expense)

                                } label: {
                                    
                                    Label("Edit", systemImage: "pencil")
                                    
                                }
                                .tint(.blue)
                                
                            }
                        }
                        

                    }
                    .frame(height: 250)

                }

            }
            .padding()

        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DashboardView()
            .environmentObject(ExpenseManager())
    }
    .navigationBarBackButtonHidden(true)
}
