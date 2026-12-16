import Foundation
import Combine

class ExpenseManager: ObservableObject {
    
    // MARK: - Current User
    
    private var currentUser: User? {
        
        guard let username = UserDefaults.standard.string(
            forKey: "CurrentUser"
        ) else {
            return nil
        }
        
        guard let data = UserDefaults.standard.data(
            forKey: "SavedUsers"
        ) else {
            return nil
        }
        
        guard let users = try? JSONDecoder().decode(
            [User].self,
            from: data
        ) else {
            return nil
        }
        
        return users.first {
            $0.username == username
        }
    }
    
    // MARK: - Save Key
    
    private var saveKey: String {
        
        guard let user = currentUser else {
            return "SavedExpenses_Guest"
        }
        
        return "SavedExpenses_\(user.id.uuidString)"
    }
    
    // MARK: - Expenses
    
    @Published var expenses: [Expense] = []
    
    let monthlyBudget: Double = 30000
    
    
    
    // MARK: - Init
    
    init() {
        
        loadExpenses()
        
        NotificationCenter.default.addObserver(
            forName: Notification.Name("UserDidLogin"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            
            self?.loadExpenses()
            
        }
    }
    
    // MARK: - Add Expense
    
    func addExpense(
        title: String,
        category: String,
        amount: Double
    ) {
        
        let newExpense = Expense(
            title: title,
            category: category,
            amount: amount,
            date: Date()
        )
        
        expenses.insert(newExpense, at: 0)
        
        saveExpenses()
    }
    
    // MARK: - Update Expense
    
    func updateExpense(
        expense: Expense,
        title: String,
        category: String,
        amount: Double
    ) {
        
        guard let index = expenses.firstIndex(
            where: { $0.id == expense.id }
        ) else {
            return
        }
        
        expenses[index].title = title
        expenses[index].category = category
        expenses[index].amount = amount
        
        saveExpenses()
    }
    
    // MARK: - Delete Expense
    
    func deleteExpense(_ expense: Expense) {
        
        expenses.removeAll {
            $0.id == expense.id
        }
        
        saveExpenses()
    }
    
    // MARK: - Budget
    
    var totalSpent: Double {
        
        expenses.reduce(0) {
            $0 + $1.amount
        }
        
    }
    
    var remainingBudget: Double {
        
        monthlyBudget - currentMonthSpent
        
    }
    
    var budgetProgress: Double {
        
        min(
            max(0, currentMonthSpent / monthlyBudget),
            1.0
        )
        
    }
    
    
    // MARK: - Financial Intelligence

    var currentMonthSpent: Double {
        financialSnapshot().spent
    }

    func financialSnapshot(now: Date = Date(), calendar: Calendar = .current) -> FinancialSnapshot {
        let day = calendar.component(.day, from: now)
        let days = calendar.range(of: .day, in: .month, for: now)?.count ?? 30
        let spent = expenses.filter {
            calendar.isDate($0.date, equalTo: now, toGranularity: .month)
        }.reduce(0) { $0 + $1.amount }
        return FinancialSnapshot(budget: monthlyBudget, spent: spent,
                                 elapsedDays: day, monthDays: days)
    }

    // MARK: - Load Expenses
    
    private func loadExpenses() {
        
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("📂 LOAD EXPENSES")
        print("👤 Current user: \(currentUser?.username ?? "NONE")")
        print("🆔 Current ID: \(currentUser?.id.uuidString ?? "NONE")")
        print("🔑 Save key: \(saveKey)")
        
        guard let data = UserDefaults.standard.data(forKey: saveKey) else {
            print("❌ NO DATA FOUND FOR THIS KEY")
            print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
            
            expenses = []
            return
        }
        
        print("✅ DATA FOUND FOR THIS KEY")
        
        do {
            expenses = try JSONDecoder().decode(
                [Expense].self,
                from: data
            )
            
            print("💰 Expenses loaded: \(expenses.count)")
            
            for expense in expenses {
                print("   - \(expense.title): \(expense.amount)")
            }
            
        } catch {
            print("❌ Failed to decode expenses: \(error)")
            expenses = []
        }
        
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    }
    
    // MARK: - Save Expenses

    private func saveExpenses() {

        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("💾 SAVE EXPENSES")
        print("👤 Current user: \(currentUser?.username ?? "NONE")")
        print("🆔 Current ID: \(currentUser?.id.uuidString ?? "NONE")")
        print("🔑 Save key: \(saveKey)")
        print("💰 Expenses being saved: \(expenses.count)")

        for expense in expenses {
            print("   - \(expense.title): \(expense.amount)")
        }

        do {

            let data = try JSONEncoder().encode(
                expenses
            )

            UserDefaults.standard.set(
                data,
                forKey: saveKey
            )

            print("✅ EXPENSES SAVED SUCCESSFULLY")
            print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        } catch {

            print(
                "❌ Failed to save expenses: \(error)"
            )

        }
    }
    
    
}

struct FinancialSnapshot {
    let budget: Double
    let spent: Double
    let elapsedDays: Int
    let monthDays: Int

    var daysRemaining: Int { max(1, monthDays - elapsedDays + 1) }
    var dailyAllowance: Double { max(0, budget - spent) / Double(daysRemaining) }
    var projectedSpending: Double { spent / Double(max(1, elapsedDays)) * Double(monthDays) }
    var projectedSurplus: Double { budget - projectedSpending }
    var insight: String {
        if budget <= 0 { return "Set a monthly budget to calculate your allowance." }
        if spent > budget { return "You have exceeded your monthly budget." }
        if projectedSurplus < 0 { return "Your current spending pace may exceed your monthly budget." }
        return "You are on track to stay within your budget at your current spending pace."
    }
}
