import SwiftUI

struct MainTabView: View {

    @EnvironmentObject var expenseManager: ExpenseManager

    var body: some View {

        TabView {

            NavigationStack {

                DashboardView()

            }
            .environmentObject(expenseManager)
            .tabItem {

                Label("Dashboard", systemImage: "house.fill")

            }

            NavigationStack { AddExpenseView() }
                .environmentObject(expenseManager)
                .tabItem { Label("Add", systemImage: "plus.circle.fill") }

            NavigationStack {

                AnalyticsView()

            }
            .environmentObject(expenseManager)
            .tabItem {

                Label("Analytics", systemImage: "chart.pie.fill")

            }
            
            NavigationStack { DreamsView() }
                .tabItem { Label("Dreams", systemImage: "target") }

            NavigationStack {

                ProfileView()

            }
            .environmentObject(expenseManager)
            .tabItem {

                Label("Profile", systemImage: "person.fill")

            }

        }

    }

}

#Preview {
    MainTabView()
        .environmentObject(ExpenseManager())
}
