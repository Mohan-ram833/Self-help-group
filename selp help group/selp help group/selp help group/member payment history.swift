import SwiftUI

struct LoanPaymentsListView: View {
    @State private var showMenu = false

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                
                // 🔹 Top Teal Bar Only
                Rectangle()
                    .fill(Color.teal)
                    .frame(height: 50)
                    .overlay(
                        Text("My Payments")
                            .foregroundColor(.white)
                            .font(.system(size: 18, weight: .medium))
                    )

                // 🔹 Thin Dynamic Underline
                Rectangle()
                    .fill(Color.white.opacity(0.9))
                    .frame(height: 2)
                    .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)

                // 🔹 Removed HStack with back & menu buttons

                // 🔹 Scrollable Payment Cards
                ScrollView {
                    VStack(spacing: 16) {
                        PaymentCardView(
                            name: "Name xxxxxxxxxx",
                            reference: "12345678",
                            request: "1234567",
                            date: "24/09/2024",
                            amount: "₹2000",
                            service: "Education Loan"
                        )

                        PaymentCardView(
                            name: "Name",
                            reference: "Reference No.",
                            request: "Service Request Number",
                            date: "Receipt Date",
                            amount: "Paid Amount",
                            service: "Service Name"
                        )
                    }
                    .padding(.top, 16)
                }

                Spacer(minLength: 10)
            }
            .background(Color(.systemGray6))
            .ignoresSafeArea(edges: .top)

            // 🔹 Side Menu retained but no button to trigger it now
            if showMenu {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showMenu = false
                        }
                    }

                SideMenuView11()
                    .transition(.move(edge: .trailing))
            }
        }
    }
}

// 🔸 Side Menu View
struct SideMenuView11: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("🔹 Menu")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top, 60)

            Button("🏠 Home") {}
            Button("👤 Profile") {}
            Button("⚙️ Settings") {}
            Button("🚪 Logout") {}

            Spacer()
        }
        .padding()
        .frame(width: 240)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(radius: 5)
        .padding(.top, 50)
        .padding(.trailing, 10)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

// 🔸 Payment Card View
struct PaymentCardView: View {
    var name: String
    var reference: String
    var request: String
    var date: String
    var amount: String
    var service: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Name: \(name)")
            Text("Reference No: \(reference)")
            Text("Service Request Number: \(request)")
            Text("Receipt Date: \(date)")
            Text("Paid Amount: \(amount)")
            Text("Service Name: \(service)")
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.teal.opacity(0.6))
        .foregroundColor(.black)
        .cornerRadius(10)
        .shadow(color: .gray.opacity(0.3), radius: 3, x: 0, y: 2)
        .padding(.horizontal)
    }
}

// 🔸 Preview
struct LoanPaymentsListView_Previews: PreviewProvider {
    static var previews: some View {
        LoanPaymentsListView()
    }
}
