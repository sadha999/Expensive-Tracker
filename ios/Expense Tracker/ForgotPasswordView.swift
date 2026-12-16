import SwiftUI

struct ForgotPasswordView: View {

    @State private var email = ""

    var body: some View {

        VStack(spacing: 20) {

            Image(systemName: "lock.rotation")
                .font(.system(size: 70))
                .foregroundColor(.orange)

            Text("Forgot Password")
                .font(.largeTitle)
                .bold()

            Text("Enter your email address and we'll help you reset your password.")
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)

            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)

            Button("Continue") {

            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.orange)
            .foregroundColor(.white)
            .cornerRadius(12)

        }
        .padding()

    }
}

#Preview {
    ForgotPasswordView()
}
