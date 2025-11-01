import SwiftUI

struct Loan: Identifiable, Codable {
    let id = UUID()
    let loan_id: String
    let name: String
    let amount: String
    let tenure: String
    let paid_amount: String
    let final_amount: String
    let status: String
    let approved_at: String
}

struct LoanTakenSummaryView: View {
    @State private var loans: [Loan] = []
    @State private var isLoading = true

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {  // Added vertical spacing between cards
                    if isLoading {
                        ProgressView("Loading Loans...")
                            .padding()
                    } else if loans.isEmpty {
                        Text("No Loans Found")
                            .foregroundColor(.gray)
                            .padding()
                    } else {
                        ForEach(loans) { loan in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Loan ID:").fontWeight(.semibold)
                                    Text(loan.loan_id)
                                }
                                HStack {
                                    Text("Name:").fontWeight(.semibold)
                                    Text(loan.name)
                                }
                                HStack {
                                    Text("Amount:").fontWeight(.semibold)
                                    Text("₹\(loan.amount)")
                                }
                                HStack {
                                    Text("Tenure:").fontWeight(.semibold)
                                    Text("\(loan.tenure) Months")
                                }
                                HStack {
                                    Text("Paid / Final:").fontWeight(.semibold)
                                    Text("₹\(loan.paid_amount) / ₹\(loan.final_amount)")
                                }
                                HStack {
                                    Text("Status:").fontWeight(.semibold)
                                    Text(loan.status)
                                }
                                HStack {
                                    Text("Approved:").fontWeight(.semibold)
                                    Text(loan.approved_at.isEmpty ? "-" : loan.approved_at)
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)  // Shadow added
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.top)
            }
            .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
            .navigationTitle("Loans Taken")
            .onAppear {
                fetchLoans()
            }
        }
    }

    func fetchLoans() {
        guard let url = URL(string: "http://localhost/self_help/fetch_loans.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        let paramName = "admin_id"
        let paramValue = "1"
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"\(paramName)\"\r\n\r\n")
        body.append("\(paramValue)\r\n")
        body.append("--\(boundary)--\r\n")

        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
            }
            guard let data = data, error == nil else { return }

            do {
                let decoded = try JSONDecoder().decode([Loan].self, from: data)
                DispatchQueue.main.async {
                    self.loans = decoded
                }
            } catch {
                print("Decoding error:", error)
            }
        }.resume()
    }
}

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

#Preview {
    LoanTakenSummaryView()
}
