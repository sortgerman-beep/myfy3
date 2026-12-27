import SwiftUI

@main
struct MystifyApp: App {
    @StateObject private var player = PlayerViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
                .preferredColorScheme(.dark)
                .tint(Color.mystifyAccent)
        }
    }
}
