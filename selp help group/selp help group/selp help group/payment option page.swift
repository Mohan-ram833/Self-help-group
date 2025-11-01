import SwiftUI

struct PaymentOptionView: View {
    @State private var selectedOption: String? = nil
    @State private var showAlert = false

    var body: some View {
        VStack(spacing: 0) {
            // 🔹 Top Bar with Title
            VStack(spacing: 0) {
                HStack {
                    Spacer()

                    // 🧾 Title
                    Text("Payment")
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()
                }
                .padding()
                .background(Color.teal)
            }

            // 🔹 Payment Options List
            VStack(spacing: 25) {
                Text("Choose Payment Method")
                    .font(.headline)
                    .padding(.top, 30)

                PaymentOptionRow(imageName: "gpay logo", width: 60, height: 60, selected: $selectedOption)
                PaymentOptionRow(imageName: "PhonePe-Logo", width: 50, height: 50, selected: $selectedOption)
                PaymentOptionRow(imageName: "Paytm-Logo", width: 60, height: 60, selected: $selectedOption)
            }

            Spacer()

            // 🔘 Pay Now Button
            Button(action: {
                showAlert = true
            }) {
                Text("Pay Now")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(selectedOption == nil ? Color.gray : Color.teal)
                    .foregroundColor(.white)
                    .cornerRadius(20)
                    .padding(.horizontal)
            }
            .disabled(selectedOption == nil)
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("Payment Initiated"),
                    message: Text("Selected Method: \(selectedOption ?? "")"),
                    dismissButton: .default(Text("OK"))
                )
            }

            Spacer(minLength: 30)
        }
        .background(Color(.systemGray6))
        .navigationTitle("Payment Option")
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .top)
    }
}

// 🔸 Payment Option Row View
struct PaymentOptionRow: View {
    let imageName: String
    let width: CGFloat
    let height: CGFloat
    @Binding var selected: String?

    var body: some View {
        Button(action: {
            selected = imageName
        }) {
            HStack(spacing: 20) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: width, height: height)
                    .cornerRadius(10)

                Spacer()

                Circle()
                    .strokeBorder(Color.gray, lineWidth: 1)
                    .background(Circle().fill(selected == imageName ? Color.teal : Color.clear))
                    .frame(width: 24, height: 24)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .gray.opacity(0.2), radius: 4, x: 0, y: 2)
            .padding(.horizontal)
        }
    }
}

// 🔸 Preview
#Preview {

        PaymentOptionView()
    
}
