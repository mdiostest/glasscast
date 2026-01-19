import Foundation
import Combine

@MainActor
final class AppViewModel: ObservableObject {
    enum AppRoute {
        case auth
        case main
    }

    @Published private(set) var route: AppRoute

    private let authService: AuthService?

    init(authService: AuthService? = nil) {
        do {
            self.authService = try authService ?? AuthService()
        } catch {
            self.authService = nil
        }

        self.route = self.authService?.currentUser == nil ? .auth : .main
    }

    func handleSignedIn() async {
        route = authService?.currentUser == nil ? .auth : .main
    }

    func handleSignedOut() async {
        route = .auth
    }
}
