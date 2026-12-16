import SwiftUI

struct RegisterView: View {
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authManager: AuthManager

    @State private var username = ""
    @State private var email = ""
    @State private var password = ""

    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {

        VStack(spacing: 20) {

            Image(systemName: "person.badge.plus.fill")
                .font(.system(size: 70))
                .foregroundColor(.green)

            Text("Create Account")
                .font(.largeTitle)
                .bold()

            TextField("Username", text: $username)
                .textFieldStyle(.roundedBorder)

            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            Button("Register") {

                if username.isEmpty || password.isEmpty {

                    alertMessage = "Please enter a username and password."
                    showAlert = true
                    return
                }

                if authManager.register(
                    username: username,
                    email: email,
                    password: password
                ) {

                    alertMessage = "Account created successfully!"
                    showAlert = true

                } else {

                    alertMessage = "Username already exists."
                    showAlert = true

                }

            }
            
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(12)

        }
        .padding()
        .alert("Register", isPresented: $showAlert) {
            
            Button("OK") {
                
                if alertMessage == "Account created successfully!" {
                    dismiss()
                }
                
            }
            
        } message: {
            
            Text(alertMessage)
            
        }

    }
}

#Preview {
    RegisterView()
    
        
}

