import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let authService: AuthService?

    init(authService: AuthService? = nil) {
        do {
            self.authService = try authService ?? AuthService()
        } catch {
            self.authService = nil
            self.errorMessage = Self.errorMessage(from: error)
        }

        self.isAuthenticated = self.authService?.currentUser != nil
    }

    func signUp(email: String, password: String) async {
        guard let authService else {
            errorMessage = "Supabase is not configured."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await authService.signUp(email: email, password: password)
            isAuthenticated = authService.currentUser != nil
        } catch {
            errorMessage = Self.errorMessage(from: error)
        }
    }

    func signIn(email: String, password: String) async {
        guard let authService else {
            errorMessage = "Supabase is not configured."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await authService.signIn(email: email, password: password)
            isAuthenticated = authService.currentUser != nil
        } catch {
            errorMessage = Self.errorMessage(from: error)
        }
    }

    func signOut() async {
        guard let authService else {
            errorMessage = "Supabase is not configured."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await authService.signOut()
            isAuthenticated = false
        } catch {
            errorMessage = Self.errorMessage(from: error)
        }
    }

    private static func errorMessage(from error: Error) -> String {
        if let appError = error as? AppError {
            switch appError {
            case .configurationMissing(let detail):
                return "Missing configuration: \(detail)"
            case .network(let message),
                 .supabase(let message),
                 .unknown(let message):
                return message
            }
        }

        return error.localizedDescription
    }
}
