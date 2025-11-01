import SwiftUI

struct SideNavigationView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 25) {
            
            // Top Bar
            HStack {
                Button(action: {
                    print("Close tapped")
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.black)
                        .padding()
                }
                
                Spacer()
                
                Image(systemName: "line.3.horizontal")
                    .foregroundColor(.black)
                    .padding()
            }
            .frame(height: 50)
            .background(Color.teal)
            .cornerRadius(10, corners: [.topLeft, .topRight])
            
            // Menu Items
            VStack(alignment: .leading, spacing: 30) {
                
                HStack {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.title2)
                    Text("Feedback")
                        .font(.headline)
                }
                
                HStack {
                    Image(systemName: "person.fill")
                        .font(.title2)
                    Text("Profile")
                        .font(.headline)
                }

                HStack {
                    Image(systemName: "creditcard.fill")
                        .font(.title2)
                    Text("Loan Payments History")
                        .font(.headline)
                }

                HStack {
                    Image(systemName: "person.3.fill")
                        .font(.title2)
                    Text("Group Info")
                        .font(.headline)
                }
                
                Divider()
            }
            .padding(.horizontal)
            .padding(.top, 20)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    SideNavigationView()
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
