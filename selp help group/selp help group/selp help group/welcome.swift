import SwiftUI

struct WelcomeLoginView: View {
    @State private var memberID: String = ""
    @State private var emailOrUsername: String = ""
    @State private var password: String = ""

    var body: some View {
        VStack(spacing: 25) {
            
            // Title
            VStack(spacing: 5) {
                Text("Welcome")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
                
                Text("Login with Email")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding(.top, 60)
            
            // Text Fields
            Group {
                TextField("Enter your Member ID", text: $memberID)
                    .textFieldStyle()
                
                TextField("Enter Email or Username", text: $emailOrUsername)
                    .textFieldStyle()
                
                SecureField("Enter Password", text: $password)
                    .textFieldStyle()
            }
            .padding(.horizontal)

            // Forgot password
            HStack {
                Spacer()
                Button(action: {
                    print("Forgot Password tapped")
                }) {
                    Text("Forgot your password?")
                        .font(.footnote)
                        .foregroundColor(.orange)
                }
                .padding(.trailing)
            }

            // Login Button
            Button(action: {
                print("Login tapped with Member ID: \(memberID)")
            }) {
                Text("Login")
                    .foregroundColor(.white)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.teal)
                    .clipShape(Capsule())
            }
            .padding(.horizontal)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6))
        .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    WelcomeLoginView()
}

// MARK: - Custom Modifier
extension View {
    func textFieldStyle() -> some View {
        self
            .padding()
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.4), lineWidth: 1)
            )
    }
}


