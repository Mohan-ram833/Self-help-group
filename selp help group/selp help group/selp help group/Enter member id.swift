import SwiftUI

struct MemberIDEntryView: View {
    @State private var memberID: String = ""
    @State private var password: String = ""
    @State private var navigateToAdmin = false
    @State private var navigateToMember = false
    @State private var errorMessage = ""
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(spacing: 20) {
            Text("Self Help Group")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.teal)
                .foregroundColor(.white)

            Image("member")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 250)
                .clipped()

            Spacer().frame(height: 10)

            TextField("Enter your Member ID", text: $memberID)
                .keyboardType(.asciiCapable)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray, lineWidth: 1))
                .padding(.horizontal)

            SecureField("Enter your Password", text: $password)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray, lineWidth: 1))
                .padding(.horizontal)

            Button("Next") {
                verifyMemberID()
            }
            .foregroundColor(.white)
            .padding()
            .frame(width: 140)
            .background(Color.teal)
            .cornerRadius(40)

           
            .font(.footnote)
            .foregroundColor(.blue)

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.footnote)
            }

            Spacer().frame(height: 200)

            .navigationDestination(isPresented: $navigateToAdmin) {
                AdminDashboardView()
            }
            .navigationDestination(isPresented: $navigateToMember) {
                MainTabView(memberID: memberID)
            }
        }
    }

    func verifyMemberID() {
        guard let url = URL(string: "http://localhost/self_help/check_member.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        let memberField = "--\(boundary)\r\nContent-Disposition: form-data; name=\"member_id\"\r\n\r\n\(memberID)\r\n"
        let passwordField = "--\(boundary)\r\nContent-Disposition: form-data; name=\"password\"\r\n\r\n\(password)\r\n"
        body.append(memberField.data(using: .utf8)!)
        body.append(passwordField.data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else { return }

            if let result = try? JSONDecoder().decode(MemberRoleResponse.self, from: data) {
                DispatchQueue.main.async {
                    if result.status == "success" {
                        if result.role == "admin" {
                            navigateToAdmin = true
                        } else if result.role == "member" {
                            navigateToMember = true
                        }
                    } else {
                        errorMessage = result.message
                    }
                }
            } else {
                DispatchQueue.main.async {
                    errorMessage = "Server error or invalid response"
                }
            }
        }.resume()
    }
}

struct MemberRoleResponse: Codable {
    let status: String
    let message: String
    let role: String?
}

// Preview
#Preview {
    MemberIDEntryView()
}
