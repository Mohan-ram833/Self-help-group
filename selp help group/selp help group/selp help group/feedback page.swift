import SwiftUI

struct FeedbackView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var memberId: String = ""
    @State private var memberName: String = ""
    @State private var feedbackText: String = ""
    @State private var showAlert = false

    var body: some View {
        ZStack {
            Color(.systemGray6).edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {

                // Top Bar
                HStack {
                    Spacer()
                    Text("Feedback")
                        .foregroundColor(.white)
                        .font(.headline)
                    Spacer()
                }
                .padding()
                .background(Color.teal)

                Spacer()

                // Member ID Field
                TextField("Enter Member ID", text: $memberId)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .padding(.horizontal)

                // Member Name Field
                TextField("Enter Member Name", text: $memberName)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .padding(.horizontal)

                // Feedback Text Field
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                        .frame(height: 120)

                    if feedbackText.isEmpty {
                        Text("Enter your feedback here...")
                            .foregroundColor(.gray)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                    }

                    TextEditor(text: $feedbackText)
                        .frame(height: 120)
                        .padding(10)
                        .foregroundColor(.black)
                        .background(Color.clear)
                        .cornerRadius(8)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                .padding(.horizontal)

                Rectangle()
                    .fill(Color.teal.opacity(0.6))
                    .frame(height: 1)
                    .padding(.horizontal)

                // Submit Button
                Button(action: {
                    submitFeedback()
                }) {
                    Text("Submit")
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 10)
                        .background(Color.teal)
                        .clipShape(Capsule())
                }
                .alert("Success", isPresented: $showAlert) {
                    Button("OK", role: .cancel) {
                        feedbackText = ""
                        memberId = ""
                        memberName = ""
                    }
                } message: {
                    Text("Feedback Submitted")
                }

                Spacer()
            }
        }
    }

    func submitFeedback() {
        guard !memberId.trimmingCharacters(in: .whitespaces).isEmpty,
              !memberName.trimmingCharacters(in: .whitespaces).isEmpty,
              !feedbackText.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        guard let url = URL(string: "http://localhost/self_help/submit_feedback.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"member_id\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(memberId)\r\n".data(using: .utf8)!)

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"member_name\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(memberName)\r\n".data(using: .utf8)!)

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"feedback\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(feedbackText)\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if error == nil {
                    showAlert = true
                }
            }
        }.resume()
    }
}

#Preview {
    FeedbackView()
}
