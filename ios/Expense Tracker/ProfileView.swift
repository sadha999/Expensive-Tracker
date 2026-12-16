import SwiftUI

struct ProfileView: View {

    @EnvironmentObject var expenseManager: ExpenseManager
    @EnvironmentObject var authManager: AuthManager

    var body: some View {

        ScrollView {

            VStack(spacing: 25) {

                // MARK: - Profile Card

                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemGray6))
                    .frame(height: 170)
                    .overlay {

                        VStack(spacing: 12) {

                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 75))
                                .foregroundColor(.green)

                            Text(authManager.currentUser?.username ?? "Guest")
                                .font(.title2)
                                .fontWeight(.bold)

                            Text("🟢 Account Active")
                                .foregroundColor(.green)

                        }

                    }

                // MARK: - Statistics

                HStack(spacing: 15) {

                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemGray6))
                        .frame(height: 110)
                        .overlay {

                            VStack {

                                Text("\(expenseManager.expenses.count)")
                                    .font(.title)
                                    .fontWeight(.bold)

                                Text("Expenses")
                                    .foregroundColor(.secondary)

                            }

                        }

                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemGray6))
                        .frame(height: 110)
                        .overlay {

                            VStack {

                                Text("₹\(Int(expenseManager.totalSpent))")
                                    .font(.title3)
                                    .fontWeight(.bold)

                                Text("Total Spent")
                                    .foregroundColor(.secondary)

                            }

                        }

                }

                // MARK: - Quick Actions

                VStack(spacing: 15) {

                    NavigationLink {
                        EditProfileView()
                            .environmentObject(authManager)
                    } label: {
                        ProfileRow(
                            icon: "person.fill",
                            title: "Edit Profile"
                        )
                    }

                    NavigationLink {
                        ChangePasswordView()
                            .environmentObject(authManager)
                    } label: {
                        ProfileRow(
                            icon: "lock.fill",
                            title: "Change Password"
                        )
                    }

                    ProfileRow(
                        icon: "hand.raised.fill",
                        title: "Privacy Policy"
                    )

                    ProfileRow(
                        icon: "square.and.arrow.up.fill",
                        title: "Share App"
                    )

                }

                // MARK: - About

                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemGray6))
                    .frame(height: 120)
                    .overlay {

                        VStack(spacing: 8) {

                            Text("Expense Tracker")
                                .font(.headline)

                            Text("Version 1.0")
                                .foregroundColor(.secondary)

                            Text("Made with ❤️ using SwiftUI")
                                .foregroundColor(.secondary)

                        }

                    }

                // MARK: - Logout

                Button {

                    authManager.logout()

                } label: {

                    Text("Logout")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(15)

                }

            }
            .padding()

        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.large)

    }

}

// MARK: - Profile Row

struct ProfileRow: View {

    let icon: String
    let title: String

    var body: some View {

        HStack {

            Image(systemName: icon)
                .foregroundColor(.green)
                .frame(width: 28)

            Text(title)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.gray)

        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)

    }

}

#Preview {

    NavigationStack {

        ProfileView()
            .environmentObject(ExpenseManager())
            .environmentObject(AuthManager())

    }

}


