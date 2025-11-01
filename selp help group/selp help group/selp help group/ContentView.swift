import SwiftUI

struct ContentView: View {
    @State private var navigateToWelcome = false

    var body: some View {
   
            VStack(spacing: 30) {
                Spacer()
                
                // App Logo or Welcome Image
                Image("start") // Make sure "start" image is in Assets
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 250)
                    .padding()

                // Start Button
                Button(action: {
                    navigateToWelcome = true
                }) {
                    Text("Start")
                        .foregroundColor(.white)
                        .font(.headline)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .clipShape(Capsule())
                        .shadow(radius: 5)
                }

                Spacer()
                   
                // Navigation to Member ID Entry Page (Hidden Link)
             
                .navigationDestination(isPresented: $navigateToWelcome) {
                    MemberIDEntryView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .ignoresSafeArea()
        
    }
}

#Preview {
    ContentView()
}
