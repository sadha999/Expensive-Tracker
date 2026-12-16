import SwiftUI

struct LoginView: View {

    @EnvironmentObject var expenseManager: ExpenseManager
    @EnvironmentObject var authManager: AuthManager

    @State private var username = ""
    @State private var password = ""

    @State private var showError = false
    @State private var isLoggedIn = false

    var body: some View {

        NavigationStack {

            VStack(spacing: 20) {

                Text("Expense Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Welcome Back")
                    .foregroundColor(.gray)

                TextField("Username", text: $username)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)

                Button {

                    let success = authManager.login(
                        username: username.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ),
                        password: password
                    )

                    if success {
                        isLoggedIn = true
                    } else {
                        showError = true
                    }

                } label: {

                    Text("Login")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)

                }
                
                NavigationLink(
                    destination: MainTabView()
                        .environmentObject(expenseManager)
                        .environmentObject(authManager),
                    isActive: $isLoggedIn
                ) {
                    EmptyView()
                }

                NavigationLink("Forgot Password?") {
                    ForgotPasswordView()
                        .environmentObject(authManager)
                }
                .padding(.top, 10)

                HStack {

                    Text("Don't have an account?")

                    NavigationLink("Register") {
                        RegisterView()
                            .environmentObject(authManager)
                    }

                }
                .padding(.top, 10)

            }
            .padding()
            .alert("Invalid Login", isPresented: $showError) {

                Button("OK") {
                    password = ""
                }

            } message: {

                Text("Username or password is incorrect.")

            }

        }

    }

}

#Preview {

    LoginView()
        .environmentObject(ExpenseManager())
        .environmentObject(AuthManager())

}
