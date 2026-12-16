import SwiftUI

struct ContentView: View {

    @EnvironmentObject var authManager: AuthManager

    @State private var username = ""
    @State private var password = ""

    @State private var isLoggedIn = false
    @State private var showRegister = false

    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {

        NavigationStack {
            
            VStack(spacing: 25) {
                
                Spacer()
                
                Image(systemName: "wallet.pass.fill")
                    .font(.system(size: 70))
                    .foregroundColor(.green)
                
                Text("Expense Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                VStack(spacing: 15) {
                    
                    TextField("Username", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal)
                
                Button {
                    
                    if authManager.login(
                        username: username,
                        password: password
                    ) {
                        
                        isLoggedIn = true
                        
                    } else {
                        
                        errorMessage = "Invalid username or password"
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
                .padding(.horizontal)
                Button {

                    showRegister = true

                } label: {

                    Text("Create New Account")
                        .foregroundColor(.blue)
                }

                Spacer()

                NavigationLink(
                    destination: RegisterView()
                        .environmentObject(authManager),
                    isActive: $showRegister
                ) {
                    EmptyView()
                }

                NavigationLink(
                    destination: MainTabView()
                        .environmentObject(authManager),
                    isActive: $isLoggedIn
                ) {
                    EmptyView()
                }

            }
            .navigationBarHidden(true)
            .alert("Login Failed", isPresented: $showError) {

                Button("OK", role: .cancel) { }

            } message: {

                Text(errorMessage)
            }
        }
    }
}

#Preview {

    ContentView()
        .environmentObject(AuthManager())
}
            
