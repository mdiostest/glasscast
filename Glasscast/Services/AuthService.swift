import Foundation
import Supabase

final class AuthService {
    typealias SupabaseUser = Supabase.User

    private let client: SupabaseClient

    init(client: SupabaseClient? = nil) throws {
        if let client {
            self.client = client
            return
        }

        self.client = try SupabaseClientProvider.client()
    }

    var currentUser: SupabaseUser? {
        client.auth.currentUser
    }

    func signUp(email: String, password: String) async throws {
        do {
            _ = try await client.auth.signUp(email: email, password: password)
        } catch {
            throw mapError(error)
        }
    }

    func signIn(email: String, password: String) async throws {
        do {
            _ = try await client.auth.signIn(email: email, password: password)
        } catch {
            throw mapError(error)
        }
    }

    func signOut() async throws {
        do {
            try await client.auth.signOut()
        } catch {
            throw mapError(error)
        }
    }

    private static func loadConfiguration() throws -> (URL, String) {
        guard
            let urlString = configValue(for: "SUPABASE_URL"),
            let anonKey = configValue(for: "SUPABASE_ANON_KEY"),
            let url = URL(string: urlString)
        else {
            throw AppError.configurationMissing("SUPABASE_URL or SUPABASE_ANON_KEY")
        }

        return (url, anonKey)
    }

    private static func configValue(for key: String) -> String? {
        let rawValue = Bundle.main.object(forInfoDictionaryKey: key) as? String
        let trimmed = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmed, !trimmed.isEmpty, !trimmed.hasPrefix("$(") else {
            return nil
        }
        return trimmed
    }

    private func mapError(_ error: Error) -> AppError {
        if let appError = error as? AppError {
            return appError
        }
        if let urlError = error as? URLError {
            return .network(urlError.localizedDescription)
        }
        return .supabase(error.localizedDescription)
    }
}
