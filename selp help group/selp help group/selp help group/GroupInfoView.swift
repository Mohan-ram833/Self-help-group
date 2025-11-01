import SwiftUI

// MARK: - Model
struct GroupMember: Identifiable, Codable {
    var id: String { member_id }
    let member_id: String
    let name: String
}

struct GroupMemberResponse: Codable {
    let status: String
    let members: [GroupMember]
}

// MARK: - Main View
struct GroupInfoView: View {
    
    // Static group info
    private let groupName = "Thamarai SHG Group"
    
    private let groupDescription = """
    தாமரை சுயஉதவி குழு என்பது புதுக்கோட்டை மாவட்டத்தைச் சேர்ந்த 10 உற்சாகமான மற்றும் உழைப்பான பெண்களால் 2021-ஆம் ஆண்டில் உருவாக்கப்பட்ட ஒரு பெண் சுயஉதவி குழு ஆகும்.

    இந்தக் குழுவின் முக்கிய நோக்கம் பெண்கள் தனிநிறைவு பெறும் வகையில் நிதி சுதந்திரம், தொழில் வளர்ச்சி, மற்றும் பரஸ்பர ஒத்துழைப்பு ஆகியவற்றை ஊக்குவிப்பதாகும்.

    தமிழக அரசின் மகளிர் சுயஉதவி திட்டத்தின் கீழ், எங்கள் குழு சில சிறு தொழில் முயற்சிகளை ஆரம்பித்து வெற்றிகரமாக நடத்தி வருகிறது. இதில் தையல் துறை, சிறு உணவுத் தயாரிப்பு, மற்றும் கைத்தறி பொருட்கள் உற்பத்தி போன்றவை அடங்கும்.

    ஒவ்வொரு மாதமும் உறுப்பினர்கள் மத்தியளவில் சேமிப்பு செய்து, அந்த நிதியை தேவையான உறுப்பினர்களுக்கு கடனாக வழங்கி, அவர்களது கல்வி, தொழில், மற்றும் குடும்ப தேவைகளை பூர்த்தி செய்ய உதவுகிறோம்.

    எங்கள் குழு வாரம் தோறும் சந்திக்கிறது, பயிற்சி முகாம்கள், சமூக விழிப்புணர்வு நடவடிக்கைகள் மற்றும் நிகழ்வுகள் நடத்துகிறது.

    2024 ஆம் ஆண்டு சிறந்த SHG விருது பெற்றதுடன், எங்கள் தையல் உற்பத்தி நிலையம் பல குடும்பங்களுக்கு நிலையான வருமானத்தை உருவாக்கி வருகிறது.

    தாமரை SHG என்பது ஊடகவியல், ஒற்றுமை மற்றும் சுயநிறைவு என்பவற்றின் அடையாளமாகக் கொண்டாடப்படுகிறது. எதிர்காலத்தில் மேலும் பல பெண்களை ஊக்குவிக்க எங்கள் குழு உறுதியாக செயல்படுகிறது.
    """
    
    private let groupAddress = "No. 23A, SHG Lane, Panapakkam, TN - 631052"
    
    // Banner from assets
    private let groupBannerAssetName = "group_banner"
    
    // Achievements: (image name in Assets, description)
    private let achievements: [(String, String)] = [
        ("tailering", "Started tailoring unit – ₹50,000/month revenue"),
        ("award", "Won Best SHG Award 2024")
    ]
    
    // Members from backend
    @State private var groupMembers: [GroupMember] = []
    
    var body: some View {
        NavigationStack {
            ScrollView {
                // Group Banner
                Image(groupMembers.isEmpty ? groupBannerAssetName : "member")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .clipped()
                
                // Group Name
                Text(groupName)
                    .font(.title)
                    .bold()
                    .padding(.top)
                
                // Description
                Text(groupDescription)
                    .padding(.horizontal)
                    .padding(.bottom)
                
                // Members
                VStack(alignment: .leading) {
                    Text("🧑‍🤝‍🧑 உறுப்பினர்கள்:")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(groupMembers) { member in
                        HStack {
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.teal)
                            
                            VStack(alignment: .leading) {
                                Text(member.name)
                                    .font(.subheadline)
                                Text("Member ID: \(member.member_id)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 4)
                    }
                }
                .padding(.bottom)
                
                // Achievements
                VStack(alignment: .leading) {
                    Text("🏆 சாதனைகள்:")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(achievements, id: \.1) { imageName, title in
                        VStack(alignment: .leading) {
                            Image(imageName)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 150)
                                .clipped()
                                .cornerRadius(10)
                                .padding(.horizontal)
                            
                            Text(title)
                                .font(.subheadline)
                                .padding(.horizontal)
                                .padding(.bottom, 8)
                        }
                    }
                }
                
                // Address
                VStack(alignment: .leading) {
                    Text("📍 முகவரி:")
                        .font(.headline)
                        .padding(.horizontal)
                    Text(groupAddress)
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Group Info")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                fetchGroupMembers()
            }
        }
    }
    
    // MARK: - Fetch Members from Backend
    func fetchGroupMembers() {
        guard let url = URL(string: "http://localhost/self_help/get_all_members.php") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = "".data(using: .utf8) // No parameters needed
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            guard let data = data, error == nil else {
                print("Fetch error: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            do {
                let response = try JSONDecoder().decode(GroupMemberResponse.self, from: data)
                if response.status == "success" {
                    DispatchQueue.main.async {
                        self.groupMembers = response.members
                    }
                } else {
                    print("API failed: \(response.status)")
                }
            } catch {
                print("Decoding error: \(error.localizedDescription)")
            }
        }.resume()
    }
}

// MARK: - Preview
struct GroupInfoView_Previews: PreviewProvider {
    static var previews: some View {
        GroupInfoView()
    }
}
