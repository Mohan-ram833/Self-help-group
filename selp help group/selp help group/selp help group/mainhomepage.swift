import SwiftUI
import UserNotifications

struct LoanAppView: View {
    let memberID: String

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Rectangle()
                    .fill(Color.teal)
                    .frame(height: 4)

                VStack(spacing: 12) {
                    Image("member")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.3))
                                .overlay(
                                    VStack {
                                        Image(systemName: "person.3.fill")
                                            .font(.largeTitle)
                                            .foregroundColor(.gray)
                                        Text("Meeting Image")
                                            .foregroundColor(.gray)
                                    }
                                )
                        )
                }
                .padding(.horizontal)
                .padding(.top)

                VStack(spacing: 12) {
                    NavigationLink(destination: ApplyLoanFormView(memberID: memberID)) {
                        ActionButton(title: "Apply for Loan", icon: "doc.text.fill")
                    }
                    
                    NavigationLink(destination: LoanDueListView(memberID: memberID)) {
                        ActionButton(title: "Loan Due List", icon: "list.bullet")
                    }
                    
                    NavigationLink(destination: LoanTenureView(memberID: memberID)) {
                        ActionButton(title: "Loan Tenure Time", icon: "clock.fill")
                    }
                    
                    NavigationLink(destination: GroupInfoView()) {
                        ActionButton(title: "Group Info", icon: "creditcard.fill")
                    }
                }
                .padding(.horizontal)

                Spacer(minLength: 100)
            }
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Self Help Group")
                        .font(.headline)
                        .foregroundColor(.black)  // Ensures black color
                }

               
            }
            .toolbarBackground  (Color.teal, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .background(Color(.systemGray6))
            .onAppear {
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
                    print(granted ? "Notification permission granted" : "Permission denied")
                }
            }
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.white)
                .font(.system(size: 18))
            Text(title)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .medium))
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.7))
                .font(.system(size: 14))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.teal)
        .cornerRadius(8)
    }
}


// MARK: - Preview
#Preview {
    LoanAppView(memberID: "M1001")
}
