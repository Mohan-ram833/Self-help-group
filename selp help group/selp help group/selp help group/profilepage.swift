import SwiftUI

struct ProfileView: View {
    @State private var profile: MemberProfile? = nil
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var isEditMode = false
    @State private var isLoggedOut = false

    @State private var editName = ""
    @State private var editGender = ""
    @State private var editDob = ""
    @State private var editAadhar = ""
    @State private var editPhone = ""
    @State private var editEmail = ""
    @State private var editAddress = ""

    var memberId: String

    var body: some View {
        VStack(spacing: 20) {

            // Top Bar (Info button removed)
            HStack {
                Spacer()

                Text("My Profile")
                    .font(.headline)
                    .foregroundColor(.white)

                Spacer()

                Button(action: {
                    isLoggedOut = true
                }) {
                    Image(systemName: "power.circle.fill")
                        .foregroundColor(.white)
                        .font(.title3)
                }
                .padding(.trailing, 16)
            }
            .frame(height: 50)
            .background(Color.teal)

            VStack(spacing: 8) {
                ZStack(alignment: .bottomTrailing) {
                    Image(systemName: "person.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .padding()
                        .background(Color.teal)
                        .clipShape(Circle())
                        .foregroundColor(.black)

                    Button(action: {
                        if let profile = profile {
                            editName = profile.name
                            editGender = profile.gender
                            editDob = profile.dob
                            editAadhar = profile.aadhar_no
                            editPhone = profile.phone_no
                            editEmail = profile.email
                            editAddress = profile.address
                            isEditMode = true
                        }
                    }) {
                        Image(systemName: "pencil.circle.fill")
                            .resizable()
                            .frame(width: 28, height: 28)
                            .foregroundColor(.blue)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(radius: 2)
                    }
                }

                Text("Your Profile")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            if isLoading {
                ProgressView("Loading...")
            } else if let profile = profile {
                if isEditMode {
                    VStack(alignment: .leading, spacing: 10) {
                        EditableProfileRow(label: "Name", text: $editName)
                        EditableProfileRow(label: "Date of Birth", text: $editDob)
                        EditableProfileRow(label: "Gender", text: $editGender)
                        EditableProfileRow(label: "Aadhar No", text: $editAadhar)
                        EditableProfileRow(label: "Contact No", text: $editPhone)
                        EditableProfileRow(label: "Email", text: $editEmail)

                        Divider().padding(.vertical, 5)

                        Text("Address").font(.headline)
                        Divider()
                        EditableProfileRow(label: "Resi Address", text: $editAddress)
                    }
                    .padding(.horizontal, 30)

                    HStack(spacing: 20) {
                        Button("Update") {
                            updateProfile()
                        }
                        .padding()
                        .background(Color.teal)
                        .foregroundColor(.white)
                        .cornerRadius(8)

                        Button("Cancel") {
                            isEditMode = false
                        }
                        .padding()
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        ProfileRow(label: "Name", value: profile.name)
                        ProfileRow(label: "Date of Birth", value: profile.dob)
                        ProfileRow(label: "Gender", value: profile.gender)
                        ProfileRow(label: "Aadhar No", value: profile.aadhar_no)
                        ProfileRow(label: "Contact No", value: profile.phone_no)
                        ProfileRow(label: "Email", value: profile.email)
                        ProfileRow(label: "Address", value: profile.address)
                    }
                    .padding(.horizontal, 30)
                }
            } else if !errorMessage.isEmpty {
                Text(errorMessage).foregroundColor(.red)
            }

            Spacer()
        }
        .onAppear {
            fetchProfile(memberId: memberId)
        }
        .navigationDestination(isPresented: $isLoggedOut) {
            MemberIDEntryView()
        }
    }

    func fetchProfile(memberId: String) {
        guard let url = URL(string: "http://localhost/self_help/profile.php") else {
            errorMessage = "Invalid URL"
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let body = "member_id=\(memberId)"
        request.httpBody = body.data(using: .utf8)

        isLoading = true

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false

                if let error = error {
                    errorMessage = error.localizedDescription
                    return
                }

                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }

                do {
                    let result = try JSONDecoder().decode(ProfileResponse.self, from: data)
                    if result.status.lowercased() == "success", let profileData = result.profile {
                        self.profile = profileData
                    } else {
                        errorMessage = "Profile not found"
                    }
                } catch {
                    errorMessage = "Failed to parse data"
                }
            }
        }.resume()
    }

    func updateProfile() {
        guard let url = URL(string: "http://localhost/self_help/update_profile.php") else {
            errorMessage = "Invalid URL"
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        func appendFormField(_ name: String, _ value: String) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        appendFormField("member_id", memberId)
        appendFormField("name", editName)
        appendFormField("gender", editGender)
        appendFormField("dob", editDob)
        appendFormField("aadhar_no", editAadhar)
        appendFormField("phone_no", editPhone)
        appendFormField("email", editEmail)
        appendFormField("address", editAddress)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        isLoading = true
        errorMessage = ""

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false

                if let error = error {
                    errorMessage = error.localizedDescription
                    return
                }

                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }

                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let status = json["status"] as? String {
                    if status == "success" {
                        isEditMode = false
                        fetchProfile(memberId: memberId)
                    } else {
                        errorMessage = json["message"] as? String ?? "Update failed"
                    }
                } else {
                    errorMessage = "Failed to parse response"
                }
            }
        }.resume()
    }
}

struct ProfileRow: View {
    var label: String
    var value: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundColor(.gray)
        }
    }
}

struct EditableProfileRow: View {
    var label: String
    @Binding var text: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField(label, text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .frame(width: 180)
        }
    }
}

struct MemberProfile: Codable {
    let member_id: String
    let name: String
    let gender: String
    let dob: String
    let aadhar_no: String
    let phone_no: String
    let email: String
    let address: String
}

struct ProfileResponse: Codable {
    let status: String
    let profile: MemberProfile?
}

#Preview {
    ProfileView(memberId: "M1002")
}
