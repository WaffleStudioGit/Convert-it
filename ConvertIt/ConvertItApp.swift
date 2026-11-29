import SwiftUI

@main
struct ConvertItApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .preferredColorScheme(.dark)
                .tint(CIColor.accent)
        }
    }
}
