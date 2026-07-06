import SwiftUI

@main
struct WecomCloneApp: App {
    @StateObject private var profile = UserProfile()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(profile)
        }
    }
}
