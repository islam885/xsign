import SwiftUI

@main
struct XSignApp: App {
    var body: some Scene {
        WindowGroup {
            FilesView()
                .preferredColorScheme(.dark)
        }
    }
}