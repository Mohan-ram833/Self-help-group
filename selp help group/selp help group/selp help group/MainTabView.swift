import SwiftUI

struct MainTabView: View {
    let memberID: String

    var body: some View {
        NavigationStack {
            TabView {
                LoanAppView(memberID: memberID)
                    .tabItem {
                        Image(systemName: "house.fill")
                        Text("Home")
                    }

                FeedbackView()
                    .tabItem {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                        Text("Feedback")
                    }

                AdminPaymentListView()
                    .tabItem {
                        Image(systemName: "list.bullet.rectangle.fill")
                        Text("Loan History")
                    }

                ProfileView(memberId: memberID)
                    .tabItem {
                        Image(systemName: "person.crop.circle.fill")
                        Text("Profile")
                    }
            }
            .accentColor(.teal)
            .navigationTitle("Self Help Group")  // Global title
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
        }
    }
}

// MARK: - Preview
#Preview {
    MainTabView(memberID: "M1001")
}
