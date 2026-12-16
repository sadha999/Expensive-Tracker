import SwiftUI

@main
struct Expense_TrackerApp: App {

    @StateObject private var expenseManager = ExpenseManager()
    @StateObject private var authManager = AuthManager()

    var body: some Scene {

        WindowGroup {

            LoginView()
                .environmentObject(expenseManager)
                .environmentObject(authManager)

        }

    }

}
