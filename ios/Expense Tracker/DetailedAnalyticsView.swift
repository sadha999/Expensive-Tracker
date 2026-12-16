import SwiftUI
import Charts

struct DetailedAnalyticsView: View {

    @EnvironmentObject var expenseManager: ExpenseManager

    @State private var selectedTab = "Overview"

    let tabs = [
        "Overview",
        "Trends",
        "Categories",
        "Budget"
    ]

    // MARK: - Statistics

    var totalSpent: Double {
        expenseManager.totalSpent
    }

    var biggestExpense: Expense? {
        expenseManager.expenses.max { $0.amount < $1.amount }
    }

    var averageExpense: Double {

        guard !expenseManager.expenses.isEmpty else {
            return 0
        }

        return totalSpent / Double(expenseManager.expenses.count)
    }

    var body: some View {

        VStack(spacing: 20) {

            Picker("", selection: $selectedTab) {

                ForEach(tabs, id: \.self) { tab in
                    Text(tab)
                        .tag(tab)
                }

            }
            .pickerStyle(.segmented)

            switch selectedTab {

            case "Overview":
                overviewView

            case "Trends":
                trendsView

            case "Categories":
                categoriesView

            case "Budget":
                budgetView

            default:
                overviewView
            }

        }
        .padding()
        .navigationTitle("Detailed Analytics")
        .navigationBarTitleDisplayMode(.inline)

    }

    // MARK: - Overview

    var overviewView: some View {

        ScrollView {

            VStack(spacing: 18) {

                // Total Spending

                AnalyticsCard {

                    VStack(alignment: .leading, spacing: 8) {

                        Text("💰 Total Spending")
                            .font(.headline)

                        Text("₹\(Int(totalSpent))")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.green)

                        Text("\(expenseManager.expenses.count) Expenses Recorded")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                    }

                }

                // Biggest Expense

                if let biggestExpense = biggestExpense {

                    AnalyticsCard {

                        VStack(alignment: .leading, spacing: 8) {

                            Text("🏆 Biggest Expense")
                                .font(.headline)

                            Text(biggestExpense.title)
                                .font(.title3)
                                .fontWeight(.bold)

                            Text(biggestExpense.category)
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Text("₹\(Int(biggestExpense.amount))")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.green)

                        }

                    }

                }

                // Average Expense

                AnalyticsCard {

                    VStack(alignment: .leading, spacing: 8) {

                        Text("📊 Average Expense")
                            .font(.headline)

                        Text("₹\(Int(averageExpense))")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)

                        Text("Average per expense")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                    }

                }
                
                Spacer(minLength: 20)

            }
        }

    }

    // MARK: - Trends

    var trendsView: some View {

        ScrollView {

            AnalyticsCard {

                VStack(alignment: .leading, spacing: 15) {

                    Text("📈 Spending Trend")
                        .font(.headline)

                    Chart {

                        ForEach(Array(expenseManager.expenses.enumerated()),
                                id: \.element.id) { index, expense in

                            LineMark(
                                x: .value("Expense", index + 1),
                                y: .value("Amount", expense.amount)
                            )

                            PointMark(
                                x: .value("Expense", index + 1),
                                y: .value("Amount", expense.amount)
                            )

                        }

                    }
                    .frame(height: 250)

                    Text("Your recent spending trend.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                }

            }
            .padding(.top, 10)

        }

    }

    // MARK: - Categories

    var categoriesView: some View {

        let grouped = Dictionary(grouping: expenseManager.expenses) {
            $0.category
        }

        let totals = grouped.map { category, expenses in
            (
                category,
                expenses.reduce(0) { $0 + $1.amount }
            )
        }

        return ScrollView {

            AnalyticsCard {

                VStack(alignment: .leading, spacing: 18) {

                    Text("🥧 Spending by Category")
                        .font(.headline)

                    Chart {

                        ForEach(totals, id: \.0) { item in

                            SectorMark(
                                angle: .value(
                                    "Amount",
                                    item.1
                                )
                            )
                            .foregroundStyle(
                                by: .value(
                                    "Category",
                                    item.0
                                )
                            )

                        }

                    }
                    .frame(height: 280)

                    Divider()

                    ForEach(totals, id: \.0) { item in

                        HStack {

                            Text(item.0)

                            Spacer()

                            Text("₹\(Int(item.1))")
                                .fontWeight(.bold)

                        }

                    }

                }

            }
            .padding(.top, 10)

        }

    }

    // MARK: - Budget

    var budgetView: some View {

        ScrollView {

            VStack(spacing: 18) {

                AnalyticsCard {

                    VStack(alignment: .leading, spacing: 12) {

                        Text("💳 Monthly Budget")
                            .font(.headline)

                        ProgressView(
                            value: expenseManager.budgetProgress
                        )

                        HStack {

                            Text("Spent")

                            Spacer()

                            Text("₹\(Int(expenseManager.totalSpent))")

                        }

                        HStack {

                            Text("Remaining")

                            Spacer()

                            Text("₹\(Int(expenseManager.remainingBudget))")
                                .foregroundColor(
                                    expenseManager.remainingBudget >= 0
                                    ? .green
                                    : .red
                                )

                        }

                    }

                }

            }
            .padding(.top, 10)

        }

    }

    // MARK: - Reusable Card

    struct AnalyticsCard<Content: View>: View {

        @ViewBuilder
        var content: Content

        var body: some View {

            content
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 20
                    )
                )

        }

    }

}

#Preview {

    NavigationStack {

        DetailedAnalyticsView()
            .environmentObject(
                ExpenseManager()
            )

    }

}
                
                
    
