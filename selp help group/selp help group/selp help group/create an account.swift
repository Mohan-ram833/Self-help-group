import SwiftUI

struct CreateAccountView: View {
    @State private var password: String = ""
    @State private var confirmPassword: String = ""

    var body: some View {
        VStack(spacing: 20) {
            // Logo and Title
            VStack(spacing: 8) {
                Image("selfhelp") // Add this image to Assets
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180)

                
            }

            // Create Account Title
            Text("CREATE AN ACCOUNT")
                .font(.title3)
                .foregroundColor(.orange)
                .bold()

            // Terms & Conditions
            Text("By creating an account, you agree to our ")
                .font(.footnote)
                .foregroundColor(.gray)
            + Text("Privacy policy ")
                .font(.footnote)
                .foregroundColor(.orange)
            + Text("and ")
                .font(.footnote)
                .foregroundColor(.gray)
            + Text("Terms of use.")
                .font(.footnote)
                .foregroundColor(.orange)

            // Password Fields
            Group {
                SecureField("Enter Password", text: $password)
                    .padding()
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.4))
                    )

                SecureField("Confirm Password", text: $confirmPassword)
                    .padding()
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.4))
                    )
            }
            .padding(.horizontal)

            // Create Account Button
            Button(action: {
                print("Account Created with Password: \(password)")
            }) {
                Text("CREATE ACCOUNT")
                    .foregroundColor(.white)
                    .font(.headline)
                    .padding(.horizontal, 50)
                    .padding(.vertical, 12)
                    .background(Color.teal)
                    .clipShape(Capsule())
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6))
        .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    CreateAccountView()
}


