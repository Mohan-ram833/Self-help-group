import SwiftUI

struct ApplyLoanFormView: View {
    @State private var name = ""
    @State private var amount = ""
    @State private var purpose = ""
    @State private var tenure = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    let memberID: String
    
    var body: some View {
        Form {
            Section(header: Text("Loan Details")) {
                TextField("Full Name", text: $name)
                TextField("Amount", text: $amount)
                    .keyboardType(.decimalPad)
                TextField("Purpose", text: $purpose)
                TextField("Tenure (months)", text: $tenure)
                    .keyboardType(.numberPad)
            }

            Button("Submit Application") {
                submitLoanApplication()
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .foregroundColor(.white)
            .padding()
            .background(Color.teal)
            .cornerRadius(10)
        }
        .navigationTitle("Apply for Loan")
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Status"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }

    func submitLoanApplication() {
        guard let url = URL(string: "http://localhost/self_help/submit_loan.php") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        let formFields: [String: String] = [
            "member_id": memberID,
            "name": name,
            "amount": amount,
            "purpose": purpose,
            "tenure": tenure
        ]

        // Build body as multipart
        var body = Data()
        for (key, value) in formFields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let data = data, var responseString = String(data: data, encoding: .utf8) {
                    responseString = responseString.trimmingCharacters(in: .whitespacesAndNewlines)
                    alertMessage = responseString
                    showAlert = true
                    if responseString.lowercased().contains("success") {
                        name = ""
                        amount = ""
                        purpose = ""
                        tenure = ""
                    }
                } else if let error = error {
                    alertMessage = "Error: \(error.localizedDescription)"
                    showAlert = true
                } else {
                    alertMessage = "Unknown error occurred"
                    showAlert = true
                }
            }
        }.resume()
    }
}

// MARK: - Preview
struct ApplyLoanFormView_Previews: PreviewProvider {
    static var previews: some View {
        ApplyLoanFormView(memberID: "M1001")
    }
}

