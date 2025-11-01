import SwiftUI

struct CustomTextField: View {
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var textColor: Color = .blue
    var borderColor: Color = .gray.opacity(0.5)
    var backgroundColor: Color = .gray.opacity(0.2)

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .textContentType(.username) // Prevent autofill issues
                }
            }
            .keyboardType(keyboardType)
            .textInputAutocapitalization(.never)
            .disableAutocorrection(true)
            .foregroundColor(textColor)
            .padding()
            .background(backgroundColor)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }
}
