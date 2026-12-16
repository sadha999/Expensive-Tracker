import SwiftUI
import Charts

struct AnalyticsView: View {

    @EnvironmentObject var expenseManager: ExpenseManager
    
    var biggestExpense: Expense? {
        expenseManager.expenses.max { $0.amount < $1.amount }
    }

    var categoryTotals: [(String, Double)] {

        let grouped = Dictionary(grouping: expenseManager.expenses) { expense in
            expense.category
        }

        return grouped.map { category, expenses in

            let total = expenses.reduce(0) { $0 + $1.amount }

            return (category, total)

        }
        .sorted { $0.1 > $1.1 }

    }
    
    
    // 👇 ADD THIS HERE

    var pieData: [PieSlice] {
        
       let colors: [Color] = [
            .blue,
            .green,
            .orange,
            .purple,
            .pink,
            .red,
            .mint,
            .cyan
        ]

        return categoryTotals.enumerated().map { index, item in

            PieSlice(
                category: item.0,
                amount: item.1,
                color: colors[index % colors.count]
            )

        }

    }
    
    var recentExpenses: [Expense] {
        Array(expenseManager.expenses.suffix(7))
    }
    
    var budgetPercentage: Double {

        guard expenseManager.monthlyBudget > 0 else {
            return 0
        }

        return (expenseManager.currentMonthSpent / expenseManager.monthlyBudget) * 100
    }
    
    var currentMonthExpenses: Double {

        let calendar = Calendar.current

        return expenseManager.expenses
            .filter {
                calendar.isDate($0.date, equalTo: Date(), toGranularity: .month)
            }
            .reduce(0) { $0 + $1.amount }

    }
    
    var averageExpense: Double {

        guard !expenseManager.expenses.isEmpty else {
            return 0
        }

        return expenseManager.totalSpent / Double(expenseManager.expenses.count)

    }
    
    
    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 25) {

                Text("📊 Analytics")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                VStack(alignment: .leading, spacing: 12) {

                    Text("Total Spending")
                        .foregroundColor(.secondary)

                    Text("₹\(Int(expenseManager.totalSpent))")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundColor(.green)

                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(20)
                
                FinancialIntelligenceCard(expenseManager: expenseManager)

                // 👇 Budget Performance Card goes here

                VStack(alignment: .leading, spacing: 15) {

                    Text("🎯 Budget Performance")
                        .font(.headline)

                    Text("Budget")
                        .foregroundColor(.secondary)

                    Text("₹\(Int(expenseManager.monthlyBudget))")
                        .font(.title2)
                        .fontWeight(.bold)

                    ProgressView(value: min(budgetPercentage, 100), total: 100)
                        .tint(budgetPercentage > 100 ? .red : .green)

                    Text(String(format: "%.0f%% of budget used", budgetPercentage))
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if expenseManager.monthlyBudget <= 0 {
                        Text("Set a monthly budget on the dashboard.").foregroundColor(.secondary)
                    } else if budgetPercentage > 100 {

                        Text("⚠️ Budget exceeded by ₹\(Int(expenseManager.currentMonthSpent - expenseManager.monthlyBudget))")
                            .foregroundColor(.red)
                            .fontWeight(.semibold)

                    } else {

                        Text("✅ Remaining Budget: ₹\(Int(expenseManager.monthlyBudget - expenseManager.currentMonthSpent))")
                            .foregroundColor(.green)
                            .fontWeight(.semibold)

                    }

                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(20)
                
                
                VStack(alignment: .leading, spacing: 12) {

                    Text("📅 This Month")
                        .font(.headline)

                    Text("₹\(Int(currentMonthExpenses))")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.blue)

                    Text("Spent this month")
                        .foregroundColor(.secondary)

                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(20)
                
                VStack(alignment: .leading, spacing: 12) {

                    Text("💰 Average Expense")
                        .font(.headline)

                    Text("₹\(Int(averageExpense))")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.orange)

                    Text("Average per transaction")
                        .foregroundColor(.secondary)

                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(20)
                
                if let biggestExpense = biggestExpense {

                    VStack(alignment: .leading, spacing: 12) {

                        Text("🏆 Biggest Expense")
                            .foregroundColor(.secondary)

                        Text(biggestExpense.title)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("₹\(Int(biggestExpense.amount))")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.green)

                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)

                }
                
                // 👇 PASTE THE NEW CARD HERE

                VStack(alignment: .leading, spacing: 12) {

                    Text("📈 Total Expenses")
                        .foregroundColor(.secondary)

                    Text("\(expenseManager.expenses.count)")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundColor(.blue)

                    Text(expenseManager.expenses.count == 1 ? "Expense Recorded" : "Expenses Recorded")
                        .foregroundColor(.secondary)

                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(20)

            }
            
            
            // 👇 Spending by Category Card ← PASTE STEP 2 HERE

            VStack(alignment: .leading, spacing: 15) {

                Text("🥧 Spending by Category")
                    .font(.headline)

                Chart {

                    ForEach(categoryTotals, id: \.0) { category, total in
                        
                        SectorMark(
                            angle: .value("Amount", total)
                        )
                        .foregroundStyle(by: .value("Category", category))
                        
                    }

                }
                .frame(height: 300)
                    

                }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemGray6))
            .cornerRadius(20)
            
            VStack(alignment: .leading, spacing: 15) {

                Text("📈 Spending Trend")
                    .font(.headline)

                Chart {

                    ForEach(recentExpenses) { expense in

                        LineMark(
                            x: .value("Date", expense.date),
                            y: .value("Amount", expense.amount)
                        )

                        PointMark(
                            x: .value("Date", expense.date),
                            y: .value("Amount", expense.amount)
                        )

                    }

                }
                .frame(height: 250)

            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemGray6))
            .cornerRadius(20)
            
            
            NavigationLink(destination: DetailedAnalyticsView()) {

                HStack {

                    Text("View Detailed Analytics")
                        .font(.headline)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.headline)

                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(18)

            }
            
            .padding()

        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)

    }

}

#Preview {
    AnalyticsView()
        .environmentObject(ExpenseManager())
}
