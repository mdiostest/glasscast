
import SwiftUI

struct ContentView: View {
    @StateObject private var appViewModel = AppViewModel()

    var body: some View {
        switch appViewModel.route {
        case .auth:
            AuthView(onAuthenticated: {
                Task {
                    await appViewModel.handleSignedIn()
                }
            })
        case .main:
            MainTabView(onSignedOut: {
                Task {
                    await appViewModel.handleSignedOut()
                }
            })
        }
    }
}
