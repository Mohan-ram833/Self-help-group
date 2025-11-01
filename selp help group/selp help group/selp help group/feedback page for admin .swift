import SwiftUI

// MARK: - Feedback Model
struct Feedback: Identifiable, Codable {
    let id: String
    let member_id: String
    let member_name: String
    let message: String
    let submitted_at: String
}

// MARK: - Admin Feedback View
struct FeedbackViews: View {
    @State private var feedbacks: [Feedback] = []
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
      
            VStack(spacing: 20) {
                Text("All Feedbacks")
                    .font(.headline)
                    .padding(.top, 20)

                if isLoading {
                    ProgressView("Loading...")
                } else if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                } else {
                    List(feedbacks) { feedback in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("#\(feedback.id)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(feedback.submitted_at)
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }

                            Text("\(feedback.member_name) (\(feedback.member_id))")
                                .font(.headline)
                                .foregroundColor(.teal)

                            Text(feedback.message)
                                .font(.body)
                                .foregroundColor(.black)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(8)
                        .shadow(radius: 2)
                    }
                    .listStyle(PlainListStyle())
                }

                Spacer()
            }
            .navigationTitle("Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.teal, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .background(Color(.systemGray6))
            .onAppear {
                fetchFeedbacks()
            }
        
    }

    func fetchFeedbacks() {
        guard let url = URL(string: "http://localhost/self_help/fetch_feedbacks.php") else {
            errorMessage = "Invalid URL"
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"admin\"\r\n\r\n".data(using: .utf8)!)
        body.append("1\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        isLoading = true

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false

                if let error = error {
                    errorMessage = error.localizedDescription
                    return
                }

                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }

                do {
                    let result = try JSONDecoder().decode([String: AnyDecodable].self, from: data)
                    if let feedbackArr = result["feedbacks"]?.value as? [[String: String]] {
                        self.feedbacks = feedbackArr.compactMap { dict in
                            guard let id = dict["id"],
                                  let member_id = dict["member_id"],
                                  let member_name = dict["member_name"],
                                  let message = dict["message"],
                                  let submitted_at = dict["submitted_at"] else { return nil }
                            return Feedback(id: id, member_id: member_id, member_name: member_name, message: message, submitted_at: submitted_at)
                        }
                    } else {
                        self.feedbacks = []
                    }
                } catch {
                    errorMessage = "Failed to load feedbacks"
                }
            }
        }.resume()
    }
}

// Helper for decoding [String: Any]
struct AnyDecodable: Decodable {
    let value: Any
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let arr = try? container.decode([[String: String]].self) {
            value = arr
        } else {
            value = try container.decode(String.self)
        }
    }
}

#Preview {
    FeedbackViews()
}
