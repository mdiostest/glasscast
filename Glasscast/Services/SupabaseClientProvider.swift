import Foundation
import Supabase

enum SupabaseClientProvider {
    private static var cachedClient: SupabaseClient?

    static func client() throws -> SupabaseClient {
        if let cachedClient {
            return cachedClient
        }

        guard
            let urlString = configValue(for: "SUPABASE_URL"),
            let anonKey = configValue(for: "SUPABASE_ANON_KEY"),
            let url = URL(string: urlString)
        else {
            throw AppError.configurationMissing("SUPABASE_URL or SUPABASE_ANON_KEY")
        }

        let client = SupabaseClient(
            supabaseURL: url,
            supabaseKey: anonKey,
            options: .init(
                auth: .init(emitLocalSessionAsInitialSession: true)
            )
        )
        cachedClient = client
        return client
    }

    private static func configValue(for key: String) -> String? {
        let rawValue = Bundle.main.object(forInfoDictionaryKey: key) as? String
        let trimmed = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let trimmed, !trimmed.isEmpty, !trimmed.hasPrefix("$(") else {
            return nil
        }
        return trimmed
    }
}
