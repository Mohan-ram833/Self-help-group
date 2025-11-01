import SwiftUI

// MARK: - Loan Overview Model
struct LoanOverview: Identifiable {
    let id = UUID()
    let amount: String
    let loanID: String
    let approvedAt: String
    let interestRate: String
}

// MARK: - Main View
struct LoanDueListView: View {
    let memberID: String

    @State private var loans: [LoanOverview] = []
    @State private var isLoading = true
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            VStack(spacing: 20) {

                // 🔷 Top Bar
                HStack {
                    Image(systemName: "line.3.horizontal")
                        .foregroundColor(.clear)
                        .padding()
                    Spacer()
                    Text("Loan Due List")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "line.3.horizontal")
                        .foregroundColor(.clear)
                        .padding()
                }
                .frame(width: 400, height: 50)
                .background(Color.teal)
                .padding(.horizontal)

                // 🔷 Content
                if isLoading {
                    ProgressView("Loading...")
                        .padding(.top, 50)
                } else if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding(.top, 50)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(loans) { loan in
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text("Loan Amount")
                                        Spacer()
                                        Text("₹\(loan.amount)")
                                    }
                                    .underline()

                                    HStack {
                                        Text("Loan ID")
                                        Spacer()
                                        Text(loan.loanID)
                                    }
                                    .underline()

                                    HStack {
                                        Text("Sanction Date")
                                        Spacer()
                                        Text(loan.approvedAt)
                                    }
                                    .underline()

                                    HStack {
                                        Text("Interest Rate")
                                        Spacer()
                                        Text("\(loan.interestRate)%")
                                    }
                                    .underline()
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top)
                    }
                }

                Spacer()
            }
            .padding(.top)
            .onAppear {
                fetchLoanOverview()
            }
        }
    }

    // MARK: - Fetch Loan Data
    func fetchLoanOverview() {
        guard let url = URL(string: "http://localhost/self_help/fetch_loan_overview.php") else {
            errorMessage = "Invalid URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        func addFormField(name: String, value: String) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        addFormField(name: "member_id", value: memberID)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async {
                isLoading = false

                if let error = error {
                    errorMessage = "Error: \(error.localizedDescription)"
                    return
                }

                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }

                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let status = json["status"] as? String, status == "success",
                       let loanArray = json["data"] as? [[String: Any]] {

                        self.loans = loanArray.map { item in
                            LoanOverview(
                                amount: item["amount"] as? String ?? "-",
                                loanID: item["loan_id"] as? String ?? "-",
                                approvedAt: (item["approved_at"] as? String)?.prefix(10).description ?? "-",
                                interestRate: item["interest_rate"] as? String ?? "-"
                            )
                        }

                    } else {
                        errorMessage = "No approved loans found"
                    }
                } catch {
                    errorMessage = "Failed to parse loan data"
                }
            }
        }.resume()
    }
}

// MARK: - Preview
struct LoanDueListView_Previews: PreviewProvider {
    static var previews: some View {
        LoanDueListView(memberID: "M1002")
    }
}
