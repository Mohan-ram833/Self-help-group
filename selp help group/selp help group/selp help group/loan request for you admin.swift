import SwiftUI

struct MemberLoanRequestView: View {
    let memberName = "Malar"
    let loanAmount = "₹50,000"
    let purpose = "Purchase of sewing machine for income generation"

    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""

    var body: some View {
        
            VStack(spacing: 0) {

                // Thin line below navigation bar
                Rectangle()
                    .fill(Color.teal)
                    .frame(height: 4)
                    .edgesIgnoringSafeArea(.top)

                // Member Name
                Text(memberName)
                    .font(.title2)
                    .padding(.top, 20)

                // Loan Details Card
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.2))
                    .overlay(
                        VStack(alignment: .leading, spacing: 10) {
                            Text("💰 Loan Amount Requested: \(loanAmount)")
                            Text("📝 Purpose: \(purpose)")
                        }
                        .padding()
                        .font(.system(size: 15))
                        .foregroundColor(.black)
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)
                    .padding(.top, 20)

                Spacer()

                // Action Buttons
                HStack(spacing: 40) {
                    Button(action: {
                        alertTitle = "Loan Accepted"
                        alertMessage = "You have accepted the loan request."
                        showAlert = true
                    }) {
                        Text("Allow")
                            .foregroundColor(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 10)
                            .background(Color.teal)
                            .cornerRadius(20)
                    }

                    Button(action: {
                        alertTitle = "Loan Rejected"
                        alertMessage = "You have rejected the loan request."
                        showAlert = true
                    }) {
                        Text("Deny")
                            .foregroundColor(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 10)
                            .background(Color.red)
                            .cornerRadius(20)
                    }
                }
                .padding(.bottom, 40)
            }
            .navigationTitle("Loan Request for You")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.teal, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .background(Color(.systemGray6))
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text(alertTitle),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
        
    }
}

// Preview
#Preview {
    MemberLoanRequestView()
}
