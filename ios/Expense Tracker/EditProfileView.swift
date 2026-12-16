import SwiftUI

struct EditProfileView: View {

    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss

     @State private var username = ""
     @State private var showSavedAlert = false

    var body: some View {

        ScrollView {

            VStack(spacing: 25) {

                // MARK: - Profile Icon

                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.green)

                Text("Edit Profile")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                // MARK: - Username

                VStack(alignment: .leading, spacing: 8) {

                    Text("Username")
                        .font(.headline)

                    TextField("Username", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()

                }

                // MARK: - Save Button

                Button {

                    authManager.updateUsername(username)
                    showSavedAlert = true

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
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {

            username = authManager.currentUser?.username ?? ""

        }
        
        .alert("Profile Updated", isPresented: $showSavedAlert) {

            Button("OK") {
                dismiss()
            }

        } message: {

            Text("Your username has been updated successfully.")

        }
    }

}

#Preview {

    NavigationStack {

        EditProfileView()
            .environmentObject(AuthManager())

    }

}
