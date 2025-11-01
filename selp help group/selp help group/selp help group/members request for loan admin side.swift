import SwiftUI

// MARK: - LoanRequest Model
struct LoanRequest: Identifiable, Codable {
    let id: String
    let member_id: String
    let name: String
    let amount: String
    let purpose: String
    let tenure: String
    let submitted_at: String
    let status: String?      // <-- Add status
    let interest_rate: String? // <-- Add interest_rate
    let loan_id: String?  // <-- Add this to your model
    let total_amount: String? // <-- Add this to your model

}

// MARK: - API Response Wrapper
struct ResponseWrapper: Codable {
    let status: String
    let data: [LoanRequest]
    let message: String?
}

// MARK: - Main View
struct LoanRequestView: View {
    @State private var loanRequests: [LoanRequest] = []
    @State private var isLoading = true
    @State private var errorMessage = ""

    var body: some View {
        
            VStack(spacing: 0) {

                // 🔷 Top Bar
                ZStack {
                    Rectangle()
                        .fill(Color.teal)
                        .frame(height: 50)
                    Text("Loan Requests")
                        .font(.headline)
                        .foregroundColor(.white)
                }

                // 🔷 Body
                if isLoading {
                    ProgressView("Loading...")
                        .padding()
                } else if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(loanRequests) { request in
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Name: \(request.name)").bold()
                                    Text("Amount: ₹\(request.amount)")
                                    Text("Purpose: \(request.purpose)")
                                    Text("Tenure: \(request.tenure) months")
                                    Text("Submitted: \(request.submitted_at)")
                                        .font(.footnote)
                                        .foregroundColor(.gray)

                                    NavigationLink(destination:
                                        MemberLoanRequestView1(request: request)) {
                                            Text("View Details")
                                                .foregroundColor(.white)
                                                .padding()
                                                .frame(maxWidth: .infinity)
                                                .background(Color.teal)
                                                .cornerRadius(8)
                                    }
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
            .onAppear {
                fetchLoanRequests()
            }
        
    }

    func fetchLoanRequests() {
        guard let url = URL(string: "http://localhost/self_help/fetch_loan_requests.php") else {
            self.errorMessage = "Invalid URL"
            self.isLoading = false
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            DispatchQueue.main.async {
                self.isLoading = false
                if let error = error {
                    self.errorMessage = "Error: \(error.localizedDescription)"
                    return
                }

                guard let data = data else {
                    self.errorMessage = "No data received"
                    return
                }

                do {
                    let decoded = try JSONDecoder().decode(ResponseWrapper.self, from: data)
                    if decoded.status == "success" {
                        self.loanRequests = decoded.data
                    } else {
                        self.errorMessage = decoded.message ?? "Unknown error"
                    }
                } catch {
                    self.errorMessage = "Parsing error: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
}

// MARK: - Detail View with Accept/Deny
struct MemberLoanRequestView1: View {
    let request: LoanRequest
    @State private var interestRate: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var localStatus: String
    @State private var localInterestRate: String?
    @Environment(\.dismiss) var dismiss

    init(request: LoanRequest) {
        self.request = request
        _localStatus = State(initialValue: request.status ?? "")
        _localInterestRate = State(initialValue: request.interest_rate)
        _interestRate = State(initialValue: request.interest_rate ?? "")
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Loan Request Details")
                .font(.title2)
                .padding(.top)

            VStack(alignment: .leading, spacing: 12) {
                Text("Member Name: \(request.name)")
                Text("Member ID: \(request.member_id)")
                Text("Loan Amount: ₹\(request.amount)")
                Text("Purpose: \(request.purpose)")
                Text("Tenure: \(request.tenure) months")
                Text("Submitted At: \(request.submitted_at)")
                if let rate = localInterestRate, !rate.isEmpty, localStatus == "accepted" {
                    Text("Interest Rate: \(rate)%")
                        .font(.headline)
                        .foregroundColor(.teal)
                }
                if let total = request.total_amount, !total.isEmpty, localStatus == "accepted" {
                    Text("Total Amount (with Interest): ₹\(total)")
                        .font(.headline)
                        .foregroundColor(.orange)
                }
                if localStatus == "accepted" {
                    Text("Status: Approved")
                        .font(.headline)
                        .foregroundColor(.green)
                } else if localStatus == "denied" {
                    Text("Status: Denied")
                        .font(.headline)
                        .foregroundColor(.red)
                }
            }
            .font(.body)
            .padding()

            Divider()
            if let loanID = request.loan_id, !loanID.isEmpty {
                Text("Loan ID: \(loanID)")
                    .font(.headline)
                    .foregroundColor(.blue)
            }


            if localStatus != "accepted" && localStatus != "denied" {
                TextField("Enter Interest Rate (%)", text: $interestRate)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                HStack(spacing: 20) {
                    Button("Accept") {
                        updateLoanStatus(status: "accepted")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)

                    Button("Deny") {
                        updateLoanStatus(status: "denied")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .padding(.horizontal)
            } else if localStatus == "accepted" {
                Button("Approved") {}
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .disabled(true)
                    .padding(.horizontal)
            } else if localStatus == "denied" {
                Button("Denied") {}
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .disabled(true)
                    .padding(.horizontal)
            }

            Spacer()
        }
        .padding()
        .navigationTitle(request.name)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Status", isPresented: $showAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text(alertMessage)
        }
    }

    func updateLoanStatus(status: String) {
        guard let url = URL(string: "http://localhost/self_help/update_loan_status.php") else {
            alertMessage = "Invalid URL"
            showAlert = true
            return
        }

        if status == "accepted" && interestRate.isEmpty {
            alertMessage = "Please enter interest rate before accepting."
            showAlert = true
            return
        }

        let boundary = "Boundary-\(UUID().uuidString)"
        var requestObj = URLRequest(url: url)
        requestObj.httpMethod = "POST"
        requestObj.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        func addField(name: String, value: String) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        addField(name: "id", value: request.id)
        addField(name: "status", value: status)
        if status == "accepted" {
            addField(name: "interest_rate", value: interestRate)
        }

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        requestObj.httpBody = body

        URLSession.shared.dataTask(with: requestObj) { data, _, error in
            DispatchQueue.main.async {
                if let error = error {
                    alertMessage = "Network error: \(error.localizedDescription)"
                    showAlert = true
                    return
                }

                guard let data = data else {
                    alertMessage = "No response data"
                    showAlert = true
                    return
                }

                if let response = try? JSONDecoder().decode([String: String].self, from: data),
                   response["status"] == "success" {
                    alertMessage = "\(status.capitalized) successfully"
                    localStatus = status
                    if status == "accepted" {
                        localInterestRate = interestRate
                    }
                } else {
                    alertMessage = "Server error or update failed"
                }
                showAlert = true
            }
        }.resume()
    }
}
// MARK: - Preview
struct LoanRequestView_Previews: PreviewProvider {
    static var previews: some View {
        LoanRequestView()
    }
}
