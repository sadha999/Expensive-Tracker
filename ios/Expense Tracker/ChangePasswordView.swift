import SwiftUI

struct ChangePasswordView: View {

    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""

    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var shouldDismiss = false

    var body: some View {

        ScrollView {

            VStack(spacing: 25) {

                // MARK: - Icon

                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)

                Text("Change Password")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                // MARK: - Password Fields

                VStack(alignment: .leading, spacing: 15) {

                    SecureField("Current Password", text: $currentPassword)
                        .textFieldStyle(.roundedBorder)

                    SecureField("New Password", text: $newPassword)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Confirm New Password", text: $confirmPassword)
                        .textFieldStyle(.roundedBorder)

                }

                // MARK: - Save Button

                Button {

                    changePassword()

                } label: {

                    Text("Save Changes")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(15)

                }

                Spacer()

            }
            .padding()

        }
        .navigationTitle("Change Password")
        .navigationBarTitleDisplayMode(.inline)
        .alert(alertTitle, isPresented: $showAlert) {

            Button("OK") {

                if shouldDismiss {
                    dismiss()
                }

            }

        } message: {

            Text(alertMessage)

        }

    }

    // MARK: - Change Password

    private func changePassword() {

        guard !currentPassword.isEmpty,
              !newPassword.isEmpty,
              !confirmPassword.isEmpty else {

            alertTitle = "Missing Information"
            alertMessage = "Please fill in all password fields."
            shouldDismiss = false
            showAlert = true
            return

        }

        guard newPassword == confirmPassword else {

            alertTitle = "Passwords Don't Match"
            alertMessage = "Please make sure the new passwords match."
            shouldDismiss = false
            showAlert = true
            return

        }

        guard newPassword.count >= 4 else {

            alertTitle = "Password Too Short"
            alertMessage = "Your new password must contain at least 4 characters."
            shouldDismiss = false
            showAlert = true
            return

        }

        guard authManager.changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword
        ) else {

            alertTitle = "Incorrect Password"
            alertMessage = "The current password you entered is incorrect."
            shouldDismiss = false
            showAlert = true
            return

        }

        alertTitle = "Password Updated"
        alertMessage = "Your password has been changed successfully."
        shouldDismiss = true
        showAlert = true

    }

}

#Preview {

    NavigationStack {

        ChangePasswordView()
            .environmentObject(AuthManager())

    }

}
