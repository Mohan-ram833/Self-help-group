import SwiftUI

// MARK: - Member Model
struct Member: Identifiable, Codable {
    let id: Int
    let member_id: String
    let name: String
    let gender: String
    let dob: String
    let aadhar_no: String
    let role: String
    let pan_no: String
    let address: String
    let email: String
    let phone_no: String
    let pan_image_path: String
    let aadhar_image_path: String
    let created_at: String
}

// MARK: - Group Members View
struct GroupMembersView: View {
    @State private var showAll = false
    @State private var members: [Member] = []
    @State private var isLoading = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                
                // 🔷 Header Bar
                ZStack {
                    Rectangle()
                        .fill(Color.teal)
                        .frame(height: 50)
                    Text("Group Members")
                        .font(.headline)
                        .foregroundColor(.white)
                }

                // 🔷 Static Profile Icon
                VStack(spacing: 8) {
                    Image(systemName: "person.3.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .padding()
                        .background(Color.teal)
                        .clipShape(Circle())
                        .foregroundColor(.black)
                }

                // 🔷 Member Scrollable List
                if isLoading {
                    ProgressView("Loading members...")
                        .padding()
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(showAll ? members : Array(members.prefix(6))) { member in
                                NavigationLink(destination: MemberDetailView(memberID: member.member_id)) {
                                    HStack {
                                        Image(systemName: "person.fill")
                                            .foregroundColor(.black)
                                        Text(member.name)
                                            .fontWeight(.medium)
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.teal)
                                    .cornerRadius(8)
                                }
                            }

                            // 🔷 Show More Button Inside ScrollView
                            if !showAll && members.count > 6 {
                                Button(action: {
                                    withAnimation {
                                        showAll = true
                                    }
                                }) {
                                    HStack {
                                        Text("See All More")
                                        Image(systemName: "chevron.down")
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(Color.teal)
                                    .foregroundColor(.white)
                                    .cornerRadius(25)
                                }
                                .padding(.top)
                            }
                        }
                        .padding(.horizontal, 30)
                    }
                    .frame(maxHeight: .infinity)
                }

                Spacer()
            }
            .padding(.top)
            .onAppear(perform: fetchMembers)
   
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Fetch Members from PHP Backend
    func fetchMembers() {
        guard let url = URL(string: "http://localhost/self_help/members.php") else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }

            do {
                struct Response: Decodable {
                    let success: Bool
                    let members: [Member]
                }

                let decoded = try JSONDecoder().decode(Response.self, from: data)
                DispatchQueue.main.async {
                    self.members = decoded.members
                    self.isLoading = false
                }
            } catch {
                print("Decoding failed: \(error)")
            }
        }.resume()
    }
}

// MARK: - Placeholder Detail View
struct MemberDetailViews: View {
    let memberID: String

    var body: some View {
        Text("Details for Member ID: \(memberID)")
            .font(.title2)
            .padding()
    }
}

// MARK: - Preview
struct GroupMembersView_Previews: PreviewProvider {
    static var previews: some View {
        GroupMembersView()
    }
}
