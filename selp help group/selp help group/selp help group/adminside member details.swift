import SwiftUI

struct MemberDetailView: View {
    let memberID: String

    @Environment(\.presentationMode) var presentationMode
    @State private var selectedImageName: String? = nil
    @State private var navigateToImage = false
    @State private var member: Member? = nil
    @State private var isLoading = true

    var body: some View {
      
            VStack(spacing: 15) {

                // Top Bar (Back arrow removed, title centered)
                HStack {
                    Spacer()
                    Text(member?.name ?? "Member Details")
                        .foregroundColor(.white)
                        .font(.headline)
                    Spacer()
                    Image(systemName: "arrow.left") // Keeps spacing
                        .foregroundColor(.clear)
                }
                .padding()
                .background(Color.teal)

                if isLoading {
                    ProgressView("Loading...")
                        .padding()
                } else if let member = member {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Group {
                                InfoRow(label: "Name", value: member.name)
                                InfoRow(label: "DOB", value: member.dob)
                                InfoRow(label: "Person ID", value: member.member_id)
                                InfoRow(label: "Date of Joining", value: member.created_at)
                                InfoRow(label: "Address", value: member.address)
                                InfoRow(label: "Phone", value: member.phone_no)
                                InfoRow(label: "Aadhar No", value: member.aadhar_no)
                                InfoRow(label: "PAN no", value: member.pan_no)
                                InfoRow(label: "Email", value: member.email)
                                InfoRow(label: "Role", value: member.role)
                            }

                            Button {
                                selectedImageName = member.pan_image_path
                                navigateToImage = true
                            } label: {
                                DocumentBox(title: "ID Proof")
                            }

                            Button {
                                selectedImageName = member.aadhar_image_path
                                navigateToImage = true
                            } label: {
                                DocumentBox(title: "Aadhar")
                            }
                        }
                        .padding()
                    }
                } else {
                    Text("Failed to load member details.")
                        .foregroundColor(.red)
                        .padding()
                }

                NavigationLink(
                    destination: ImageViewerView(imageName: selectedImageName ?? ""),
                    isActive: $navigateToImage
                ) {
                    EmptyView()
                }
            }
            .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
            .onAppear(perform: fetchMember)
        
    }

    func fetchMember() {
        guard let url = URL(string: "http://localhost/self_help/get_members.php?member_id=\(memberID)") else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else { return }
            do {
                struct Response: Decodable {
                    let success: Bool
                    let member: Member
                }
                let decoded = try JSONDecoder().decode(Response.self, from: data)
                DispatchQueue.main.async {
                    self.member = decoded.member
                    self.isLoading = false
                }
            } catch {
                print("Decoding failed: \(error)")
                self.isLoading = false
            }
        }.resume()
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text("\(label) :")
                .bold()
            Text(value)
        }
        .font(.subheadline)
    }
}

struct DocumentBox: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.black)
                .padding(.leading)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .padding(.trailing)
        }
        .frame(height: 60)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        .padding(.horizontal, 4)
    }
}

struct ImageViewerView: View {
    let imageName: String

    var body: some View {
        VStack {
            if let url = URL(string: imageName) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .background(Color.black)
                        .ignoresSafeArea()
                } placeholder: {
                    ProgressView()
                }
            } else {
                Text("Invalid Image URL")
            }
        }
        .navigationTitle("Document Viewer")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black)
    }
}

//// MARK: - Member Model
//struct Member: Identifiable, Codable {
//    let id: Int
//    let member_id: String
//    let name: String
//    let password: String
//    let gender: String
//    let dob: String
//    let aadhar_no: String
//    let pan_no: String
//    let address: String
//    let email: String
//    let phone_no: String
//    let pan_image_path: String
//    let aadhar_image_path: String
//    let created_at: String
//    let role: String
//}

// MARK: - Preview
struct MemberDetailView_Previews: PreviewProvider {
    static var previews: some View {
        MemberDetailView(memberID: "M1002")
    }
}

