import SwiftUI
import PhotosUI

struct AddMemberView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var name = ""
    @State private var gender = ""
    @State private var dob = ""
    @State private var aadharNo = ""
    @State private var panNo = ""
    @State private var address = ""
    @State private var email = ""
    @State private var phoneNo = ""

    @State private var showSuccessAlert = false
    @State private var generatedMemberID = ""
    @State private var generatedPassword = ""

    @State private var selectedPanImage: PhotosPickerItem?
    @State private var selectedAadharImage: PhotosPickerItem?
    @State private var panImage: UIImage?
    @State private var aadharImage: UIImage?
    @State private var showUploadAlert = false
    @State private var uploadType = ""

    var body: some View {
        VStack(spacing: 15) {
            // Header (without back button)
            HStack {
                Spacer()

                Text("Add Members")
                    .foregroundColor(.white)
                    .font(.headline)

                Spacer()
            }
            .padding()
            .background(Color.teal)

            ScrollView {
                VStack(spacing: 15) {
                    Group {
                        TextField("Enter your name", text: $name)
                        TextField("Gender", text: $gender)
                        TextField("Date of Birth", text: $dob)
                        TextField("Aadhar No", text: $aadharNo)
                        TextField("PAN No", text: $panNo)
                        TextField("Address", text: $address)
                        TextField("Email", text: $email)
                        TextField("Phone No", text: $phoneNo)
                    }
                    .padding()
                    .background(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.gray, lineWidth: 1))
                    .padding(.horizontal)

                    // PAN Upload
                    VStack(alignment: .leading) {
                        Text("Upload PAN Card")
                            .font(.caption)

                        PhotosPicker(selection: $selectedPanImage, matching: .images) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.1))
                                .frame(height: 100)
                                .overlay(
                                    HStack {
                                        Image(systemName: "arrow.up.doc")
                                        Text(panImage == nil ? "Upload PAN" : "Uploaded ✅")
                                    }
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.teal)
                                    .cornerRadius(5)
                                )
                        }
                        .onChange(of: selectedPanImage) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    panImage = uiImage
                                    uploadType = "PAN"
                                    showUploadAlert = true
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Aadhar Upload
                    VStack(alignment: .leading) {
                        Text("Upload Aadhar Card")
                            .font(.caption)

                        PhotosPicker(selection: $selectedAadharImage, matching: .images) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.1))
                                .frame(height: 100)
                                .overlay(
                                    HStack {
                                        Image(systemName: "arrow.up.doc")
                                        Text(aadharImage == nil ? "Upload Aadhar" : "Uploaded ✅")
                                    }
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.teal)
                                    .cornerRadius(5)
                                )
                        }
                        .onChange(of: selectedAadharImage) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    aadharImage = uiImage
                                    uploadType = "Aadhar"
                                    showUploadAlert = true
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    Button(action: {
                        saveMember()
                    }) {
                        Text("Save")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.teal)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                }
                .padding(.top)
            }
        }
        .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
        .alert(isPresented: $showUploadAlert) {
            Alert(
                title: Text("Upload Successful 📤"),
                message: Text("\(uploadType) Card uploaded successfully."),
                dismissButton: .default(Text("OK"))
            )
        }
        .alert(isPresented: $showSuccessAlert) {
            Alert(
                title: Text("Member Added ✅"),
                message: Text("Member ID: \(generatedMemberID)\nPassword: \(generatedPassword)\nUse these to login."),
                dismissButton: .default(Text("OK")) {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }

    func saveMember() {
        // Generate member ID in format M1001, M1002, ...
        let randomNumber = Int.random(in: 1000...9999)
        let id = "M\(randomNumber)"
        generatedMemberID = id

        guard let panData = panImage?.jpegData(compressionQuality: 0.8),
              let aadharData = aadharImage?.jpegData(compressionQuality: 0.8) else {
            print("Image missing")
            return
        }

        let url = URL(string: "http://localhost/self_help/add_member.php")! // Update to real server
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var data = Data()

        func appendField(_ name: String, _ value: String) {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            data.append("\(value)\r\n".data(using: .utf8)!)
        }

        func appendFile(_ name: String, _ fileName: String, _ mime: String, _ fileData: Data) {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
            data.append("Content-Type: \(mime)\r\n\r\n".data(using: .utf8)!)
            data.append(fileData)
            data.append("\r\n".data(using: .utf8)!)
        }

        appendField("member_id", id)
        appendField("name", name)
        appendField("gender", gender)
        appendField("dob", dob)
        appendField("aadhar_no", aadharNo)
        appendField("pan_no", panNo)
        appendField("address", address)
        appendField("email", email)
        appendField("phone_no", phoneNo)

        appendFile("pan_image", "pan.jpg", "image/jpeg", panData)
        appendFile("aadhar_image", "aadhar.jpg", "image/jpeg", aadharData)

        data.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = data

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let data = data,
                   let result = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let status = result["status"] as? String, status == "success" {
                    generatedMemberID = result["member_id"] as? String ?? id
                    // fallback password in format p1001 if not returned
                    if let pw = result["password"] as? String {
                        generatedPassword = pw
                    } else {
                        let randomNumber = Int.random(in: 1000...9999)
                        generatedPassword = "p\(randomNumber)"
                    }
                    showSuccessAlert = true
                }
            }
        }.resume()
    }
}

struct AddMemberView_Previews: PreviewProvider {
    static var previews: some View {
        AddMemberView()
    }
}
