import SwiftUI

// MARK: - Admin Dashboard View
struct AdminDashboardView: View {
    @State private var hasLoanRequests = true
    @State private var hasLoanPayments = true
    @State private var hasFeedback = true

    @State private var selectedPage: String? = nil
    @State private var isNavigating = false

    @Environment(\.dismiss) var dismiss  // Used to pop back to ContentView

    var body: some View {
        VStack(spacing: 20) {

            // 🔷 Top Bar with Logout Button
            HStack {
                Spacer()
                Text("Self Help")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Button(action: {
                    dismiss()  // Pops back to ContentView
                }) {
                    Image(systemName: "power")
                        .foregroundColor(.white)
                        .padding(.trailing, 16)
                }
            }
            .frame(height: 50)
            .background(Color.teal)
            .cornerRadius(10)
            .padding(.horizontal)

            // 🔷 Admin Icon & Title
            VStack(spacing: 8) {
                Image(systemName: "person.text.rectangle")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .padding()
                    .background(Color.teal)
                    .clipShape(Circle())
                    .foregroundColor(.black)

                Text("Admin Dashboard")
                    .font(.title3)
                    .fontWeight(.semibold)
            }

            // 🔷 Buttons
            VStack(spacing: 12) {
                DashboardButton(title: "List of Group Members", icon: "person.3") {
                    selectedPage = "members"
                    isNavigating = true
                }
                DashboardButton(title: "Add Members", icon: "person.badge.plus") {
                    selectedPage = "add"
                    isNavigating = true
                }
                DashboardButton(title: "Loan Taken Summary", icon: "house") {
                    selectedPage = "loanSummary"
                    isNavigating = true
                }
                DashboardButton(title: "Loan Payments List", icon: "list.bullet.rectangle.portrait", showNotification: hasLoanPayments) {
                    selectedPage = "loanPayments"
                    isNavigating = true
                }
                DashboardButton(title: "Loan Request", icon: "doc.text.fill", showNotification: hasLoanRequests) {
                    selectedPage = "loanRequest"
                    isNavigating = true
                }
                DashboardButton(title: "Users Feedback", icon: "message", showNotification: hasFeedback) {
                    selectedPage = "feedback"
                    isNavigating = true
                }

                NavigationLink(
                    destination: destinationView(for: selectedPage),
                    isActive: $isNavigating,
                    label: { EmptyView() }
                )
            }
            .padding(.horizontal, 30)

            Spacer()
        }
        .padding(.top)
        .navigationTitle("")
        .navigationBarHidden(true)
    }

    // MARK: - Page Routing
    @ViewBuilder
    func destinationView(for page: String?) -> some View {
        switch page {
        case "members":
            GroupMembersView()
        case "add":
            AddMemberView()
        case "loanSummary":
            LoanTakenSummaryView()
        case "loanPayments":
            AdminPaymentListView()
        case "loanRequest":
            LoanRequestView()
        case "feedback":
            FeedbackViews()
        default:
            Text("Page Not Found")
        }
    }
}

// MARK: - Dashboard Button Component
struct DashboardButton: View {
    var title: String
    var icon: String
    var showNotification: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 24)
                Text(title)
                    .fontWeight(.medium)
                Spacer()
                if showNotification {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 14, height: 14)
                        .padding(.trailing, 8)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.teal.opacity(0.9))
            .foregroundColor(.black)
            .cornerRadius(8)
        }
    }
}

// MARK: - Preview
#Preview {
    AdminDashboardView()
}

