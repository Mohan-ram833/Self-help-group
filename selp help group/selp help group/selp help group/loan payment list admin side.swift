import SwiftUI

// MARK: - Payment Model
struct AdminPayment: Identifiable, Codable {
    let id = UUID()
    let transaction_id: String?
    let member_id: String
    let name: String
    let loan_id: String
    let amount: String
    let paid_amount: String
    let final_amount: String
    let status: String
    let approved_at: String
}

// MARK: - Top-Level Response Model
struct AdminPaymentResponse: Codable {
    let status: String
    let payments: [AdminPayment]
}

// MARK: - Main View
struct AdminPaymentListView: View {
    @State private var payments: [AdminPayment] = []
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGray6).edgesIgnoringSafeArea(.all)

                if isLoading {
                    ProgressView("Loading Payments...")
                } else if !errorMessage.isEmpty {
                    Text(errorMessage).foregroundColor(.red).padding()
                } else {
                    List(payments) { payment in
                        AdminPaymentCard(payment: payment)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Payment List")
            .onAppear {
                fetchPayments()
            }
        }
    }

    // MARK: - Fetch Payments
    func fetchPayments() {
        isLoading = true
        errorMessage = ""

        guard let url = URL(string: "http://localhost/self_help/fetch_payment_list.php") else {
            errorMessage = "Invalid URL"
            isLoading = false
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
                    let result = try JSONDecoder().decode(AdminPaymentResponse.self, from: data)
                    if result.status.lowercased() == "success" {
                        self.payments = result.payments
                    } else {
                        errorMessage = "No records found"
                    }
                } catch {
                    errorMessage = "Failed to load payments"
                }
            }
        }.resume()
    }
}
struct AdminPaymentCard: View {
    let payment: AdminPayment

    // Split transaction_id into separate loans with date if present
    var transactionLoanList: [String] {
        guard let tx = payment.transaction_id, !tx.isEmpty else { return ["N/A"] }

        let cleaned = tx.components(separatedBy: "(").first ?? tx
        let parts = cleaned.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }

        var loans: [String] = []
        for (index, part) in parts.enumerated() {
            let loanNumber = index + 1
            let loanDetail = "Month Due \(loanNumber) - \(part)"
            loans.append(loanDetail)
        }
        return loans
    }

    var balanceAmount: Double {
        let final = Double(payment.final_amount) ?? 0
        let paid = Double(payment.paid_amount) ?? 0
        return max(final - paid, 0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Top Section: Loan ID with Teal Background
            HStack {
                Text("Loan ID:")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text(payment.loan_id)
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(8)
            .background(Color.teal)
            .cornerRadius(10)

            // Transaction IDs Section
            VStack(alignment: .leading, spacing: 4) {
                Text("Transaction IDs:")
                    .fontWeight(.semibold)

                ForEach(transactionLoanList, id: \.self) { loan in
                    Text(loan)
                        .font(.subheadline)
                        .foregroundColor(.orange)
                }
            }

            Divider()

            // Member & Status Section
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Member:")
                        .fontWeight(.semibold)
                    Text("\(payment.name) (\(payment.member_id))")
                        .foregroundColor(.teal)

                    Text("Status:")
                        .fontWeight(.semibold)
                    Text(payment.status.capitalized)
                        .foregroundColor(payment.status.lowercased() == "approved" ? .green : .orange)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text("Loan: ₹\(payment.amount)")
                    Text("Final: ₹\(payment.final_amount)")
                    Text("Paid: ₹\(payment.paid_amount)")
                    Text("Balance: ₹\(String(format: "%.2f", balanceAmount))")
                        .foregroundColor(.red)
                        .fontWeight(.bold)
                }
            }

            Divider()

            // Approved At Section
            Text("Approved At: \(payment.approved_at)")
                .font(.caption)
                .foregroundColor(.gray)

        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Preview
#Preview {
    AdminPaymentListView()
}
