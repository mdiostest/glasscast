import SwiftUI

struct GlasscastBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.06, green: 0.12, blue: 0.24),
                Color(red: 0.04, green: 0.08, blue: 0.18),
                Color(red: 0.05, green: 0.07, blue: 0.14)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
