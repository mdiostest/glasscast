
import SwiftUI

@main
struct GlasscastApp: App {
    var body: some Scene {
        WindowGroup {
            GlassEffectContainer {
                ContentView()
            }
        }
    }
}
