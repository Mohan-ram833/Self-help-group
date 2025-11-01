import SwiftUI

// MARK: - Models
struct LoanInfo: Codable {
    let amount: String
    let tenure: String
    let approved_at: String
    let interest_rate: String
    let loan_id: String
    let status: String? // <-- Add status field (optional)
}

struct LoanResponse: Codable {
    let status: String
    let data: LoanInfo?
}

struct Payment: Identifiable {
    let id = UUID()
    let month: String
    let amount: String
    let date: String
    var isPaid: Bool
    var transactionId: String?
}

// MARK: - Views
struct LoanTenureView: View {
    @State private var loanInfo: LoanInfo? = nil
    @State private var payments: [Payment] = []
    @State private var showPaymentPopup = false
    @State private var selectedPaymentIndex: Int? = nil
    @State private var transactionIdInput: String = ""
    let memberID: String

    // Add state for paid count and transaction IDs
    @State private var paidCount: Int = 0
    @State private var paidTransactionIds: [String] = []
    @State private var scrollViewId = UUID()

    var body: some View {
         
            VStack(spacing: 0) {

                Rectangle()
                    .fill(Color.teal)
                    .frame(height: 4)
                    .edgesIgnoringSafeArea(.top)

                ScrollView {
                    VStack(spacing: 16) {

                        if let loan = loanInfo {
                            VStack(spacing: 8) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Amount")
                                        Text("\u{20B9}\(loan.amount)/-")
                                            .fontWeight(.semibold)
                                    }
                                    Spacer()
                                    VStack(alignment: .leading) {
                                        Text("Duration time")
                                        Text("\(loan.tenure) months")
                                            .fontWeight(.semibold)
                                    }
                                }

                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Monthly Payment")
                                        Text("\u{20B9}\(calculateMonthlyPayment(amount: loan.amount, rate: loan.interest_rate, tenure: loan.tenure))")
                                            .fontWeight(.semibold)
                                    }
                                    Spacer()
                                    VStack(alignment: .leading) {
                                        Text("Loan Release Date")
                                        Text(loan.approved_at)
                                            .fontWeight(.semibold)
                                    }
                                }

                                Divider()

                                HStack {
                                    Text("Balance Amount")
                                    Spacer()
                                    Text("\u{20B9}\(calculateBalance())/-")
                                        .fontWeight(.semibold)
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(radius: 2)
                            .padding(.horizontal)
                        }

                        // Only show Loan Status if loanInfo is not nil (i.e., not cleared)
                        if loanInfo != nil {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Loan Status")
                                    Spacer()
                                    Text("\(calculatePaidPercentage())% Paid")
                                        .fontWeight(.semibold)
                                }
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 8)
                                    Capsule()
                                        .fill(Color.yellow)
                                        .frame(width: UIScreen.main.bounds.width * (calculatePaidPercentage() / 100), height: 8)
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(radius: 2)
                            .padding(.horizontal)
                        }

                        Text("Loan Tenure")
                            .font(.headline)
                            .padding(.top, 10)

                        Divider()

                        VStack(spacing: 12) {
                            let monthly = loanInfo != nil ? String(calculateMonthlyPayment(amount: loanInfo!.amount, rate: loanInfo!.interest_rate, tenure: loanInfo!.tenure)) : "0"
                            ForEach($payments.indices, id: \.self) { idx in
                                PaymentRow(
                                    payment: $payments[idx],
                                    isNextPayable: isNextPayable(idx: idx),
                                    onPay: {
                                        selectedPaymentIndex = idx
                                        showPaymentPopup = true
                                    },
                                    monthlyAmount: monthly
                                )
                            }
                        }
                        .padding(.horizontal)
                        Spacer(minLength: 20)
                    }
                }
                .id(scrollViewId)
                .scrollDisabled(payments.allSatisfy { $0.isPaid })
            }
            .navigationTitle("Loan Tenure Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.teal, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .background(Color(.systemGray6))
            .onAppear {
                fetchLoanInfo()
            }
            .sheet(isPresented: $showPaymentPopup) {
                PaymentPopup(transactionId: $transactionIdInput, onPay: {
                    if let idx = selectedPaymentIndex, let loan = loanInfo {
                        let payment = payments[idx]
                        print("DEBUG: About to pay. loan_id=\(loan.loan_id), amount=\(payment.amount), txn=\(transactionIdInput)")
                        makePayment(loanId: loan.loan_id, amount: payment.amount, transactionId: transactionIdInput) { success in
                            DispatchQueue.main.async {
                                if success {
                                    fetchPaidStatus(loanId: loan.loan_id)
                                    
                                    if payments.filter({ !$0.isPaid }).count == 1 {
                                        // After this payment, all will be paid
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                            scrollViewId = UUID()
                                        }
                                    }
                                } else {
                                    print("Payment failed. loan_id=\(loan.loan_id), amount=\(payment.amount), txn=\(transactionIdInput)")
                                }
                                transactionIdInput = ""
                                showPaymentPopup = false
                            }
                        }
                    } else {
                        print("ERROR: loanInfo or selectedPaymentIndex is nil. loanInfo=\(String(describing: loanInfo)), idx=\(String(describing: selectedPaymentIndex))")
                        transactionIdInput = ""
                        showPaymentPopup = false
                    }
                }, onCancel: {
                    transactionIdInput = ""
                    showPaymentPopup = false
                })
            }
        
    }

    func calculateMonthlyPayment(amount: String, rate: String, tenure: String) -> Int {
        let principal = Double(amount) ?? 0
        let interest = Double(rate) ?? 0
        let months = Double(tenure) ?? 1
        let total = principal + (principal * interest / 100)
        return Int(total / months)
    }

    func calculatePaidPercentage() -> CGFloat {
        let total = payments.count
        let paid = payments.filter { $0.isPaid }.count
        return total > 0 ? CGFloat(paid) / CGFloat(total) * 100 : 0
    }

    func fetchLoanInfo() {
        guard let url = URL(string: "http://localhost/self_help/fetch_loan_tenure.php") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let body = "member_id=\(memberID)"
        
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else { print("No data"); return }
            print("DEBUG: fetchLoanInfo response: ", String(data: data, encoding: .utf8) ?? "nil")
            // Check for cleared status
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let status = json["status"] as? String, status == "cleared" {
                print("Loan is cleared. Not displaying loan details.")
                DispatchQueue.main.async {
                    self.loanInfo = nil
                    self.payments = []
                }
                return
            }
            if let decoded = try? JSONDecoder().decode(LoanResponse.self, from: data), let loan = decoded.data {
                print("LoanInfo loaded: ", loan)
                let generated = generatePayments(loan: loan)
                print("Generated payments: ", generated)
                DispatchQueue.main.async {
                    self.loanInfo = loan
                    self.payments = generated
                    fetchPaidStatus(loanId: loan.loan_id)
                }
            } else {
                print("LoanInfo decode failed or no data")
            }
        }.resume()
    }

    // Fetch paid count and transaction IDs for the loan
    func fetchPaidStatus(loanId: String) {
        guard let url = URL(string: "http://localhost/self_help/fetch_paid_status.php") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let body = "loan_id=\(loanId)"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else { print("No data for paid status"); return }
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let paid = json["paid"] as? Int,
               let txnStr = json["transaction_id"] as? String {
                let txnArr = txnStr.split(separator: ",").map { String($0) }
                DispatchQueue.main.async {
                    self.paidCount = paid
                    self.paidTransactionIds = txnArr
                    // Update payments array
                    for i in 0..<self.payments.count {
                        if i < paid {
                            self.payments[i].isPaid = true
                            self.payments[i].transactionId = i < txnArr.count ? txnArr[i] : nil
                        } else {
                            self.payments[i].isPaid = false
                            self.payments[i].transactionId = nil
                        }
                    }
                }
            }
        }.resume()
    }

    func generatePayments(loan: LoanInfo) -> [Payment] {
        var result: [Payment] = []
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        var startDate: Date? = nil
        // Try full datetime first
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        startDate = formatter.date(from: loan.approved_at)
        // Fallback to date only
        if startDate == nil {
            formatter.dateFormat = "yyyy-MM-dd"
            startDate = formatter.date(from: loan.approved_at)
        }
        guard let validStartDate = startDate else {
            print("Date parse failed for: ", loan.approved_at)
            return result
        }
        let months = Int(loan.tenure) ?? 1
        let amount = Double(loan.amount) ?? 0
        let interest = Double(loan.interest_rate) ?? 0
        let total = amount + (amount * interest / 100)
        let monthlyDouble = total / Double(months)
        let monthly = max(Int(monthlyDouble.rounded()), 1) // Always at least 1
        let calendar = Calendar.current
        let outFormatter = DateFormatter()
        outFormatter.dateFormat = "yyyy-MM-dd"
        for i in 0..<months {
            if let payDate = calendar.date(byAdding: .month, value: i+1, to: validStartDate) {
                let monthStr = DateFormatter().monthSymbols[calendar.component(.month, from: payDate)-1]
                let dateStr = outFormatter.string(from: payDate)
                result.append(Payment(month: "\(monthStr) Payment", amount: "\(monthly)", date: dateStr, isPaid: false, transactionId: nil))
            }
        }
        return result
    }
    // Only enable "Pay" for the first unpaid payment, regardless of date
    func isNextPayable(idx: Int) -> Bool {
        if payments[idx].isPaid { return false }
        // Check previous payment
        if idx > 0 && !payments[idx - 1].isPaid { return false }
        // Check if today >= scheduled payment date
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let scheduledDate = formatter.date(from: payments[idx].date) else { return false }
        let today = Calendar.current.startOfDay(for: Date())
        return today >= scheduledDate
    }
    func calculateBalance() -> Int {
        let total = payments.reduce(0) { $0 + (Int($1.amount) ?? 0) }
        let paid = payments.filter { $0.isPaid }.reduce(0) { $0 + (Int($1.amount) ?? 0) }
        return total - paid
    }
    func makePayment(loanId: String, amount: String, transactionId: String, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "http://localhost/self_help/payment.php") else {
            completion(false)
            return
        }
        // Properly URL-encode parameters
        let encodedLoanId = loanId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? loanId
        let encodedAmount = amount.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? amount
        let encodedTxn = transactionId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? transactionId
        let body = "loan_id=\(encodedLoanId)&amount=\(encodedAmount)&transaction_id=\(encodedTxn)"
        print("DEBUG: POST body: \(body)")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else { completion(false); return }
            print("DEBUG: payment.php response: ", String(data: data, encoding: .utf8) ?? "nil")
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let status = json["status"] as? String, status == "success" {
                completion(true)
            } else {
                completion(false)
            }
        }.resume()
    }
}

struct PaymentRow: View {
    @Binding var payment: Payment
    var isNextPayable: Bool
    var onPay: () -> Void
    var monthlyAmount: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(payment.month)
                    .fontWeight(.semibold)
                Spacer()
                Text("\u{20B9}\(monthlyAmount)")
            }
            HStack {
                Text(payment.date)
                    .font(.subheadline)
                Spacer()
                if payment.isPaid {
                    Text("Paid\(payment.transactionId != nil ? " (Txn: \(payment.transactionId!))" : "")")
                        .foregroundColor(.gray)
                        .italic()
                } else {
                    Button("Pay") {
                        onPay()
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(isNextPayable ? Color.teal : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .disabled(!isNextPayable)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct PaymentPopup: View {
    @Binding var transactionId: String
    var onPay: () -> Void
    var onCancel: () -> Void
    var body: some View {
        VStack(spacing: 20) {
            Text("Pay with GPay")
                .font(.headline)
            Image("gpay")
                .resizable()
                .scaledToFit()
                .frame(width: 180, height: 180)
            TextField("Enter Transaction ID", text: $transactionId)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            HStack(spacing: 20) {
                Button("Submit") {
                    onPay()
                }
                .disabled(transactionId.isEmpty)
                .padding()
                .background(transactionId.isEmpty ? Color.gray : Color.teal)
                .foregroundColor(.white)
                .cornerRadius(8)
                Button("Cancel") {
                    onCancel()
                }
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
        }
        .padding()
    }
}

#Preview {
    LoanTenureView(memberID: "M1002")
}
