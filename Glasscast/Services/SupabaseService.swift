import Foundation
import Supabase

final class SupabaseService {
    private struct FavoriteCityRow: Codable {
        let id: UUID
        let userId: UUID
        let cityName: String
        let lat: Double
        let lon: Double
        let createdAt: String?

        private enum CodingKeys: String, CodingKey {
            case id
            case userId = "user_id"
            case cityName = "city_name"
            case lat
            case lon
            case createdAt = "created_at"
        }
    }

    private struct FavoriteCityInsert: Codable {
        let userId: UUID
        let cityName: String
        let lat: Double
        let lon: Double

        private enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case cityName = "city_name"
            case lat
            case lon
        }
    }

    private let client: SupabaseClient
    private let favoritesTable = "favorite_cities"

    init(client: SupabaseClient? = nil) throws {
        if let client {
            self.client = client
            return
        }

        self.client = try SupabaseClientProvider.client()
    }

    func fetchFavoriteCities() async throws -> [FavoriteCity] {
        let userId = try currentUserId()

        do {
            let response = try await client
                .from(favoritesTable)
                .select()
                .eq("user_id", value: userId.uuidString)
                .execute()

            let rows = try JSONDecoder().decode([FavoriteCityRow].self, from: response.data)
            return rows.map {
                FavoriteCity(
                    id: $0.id,
                    cityName: $0.cityName,
                    lat: $0.lat,
                    lon: $0.lon,
                    createdAt: Self.parseDate($0.createdAt)
                )
            }
        } catch {
            throw mapError(error)
        }
    }

    func addFavoriteCity(name: String, lat: Double, lon: Double) async throws {
        let userId = try currentUserId()
        let insert = FavoriteCityInsert(userId: userId, cityName: name, lat: lat, lon: lon)

        do {
            _ = try await client
                .from(favoritesTable)
                .insert(insert)
                .execute()
        } catch {
            throw mapError(error)
        }
    }

    func deleteFavoriteCity(id: UUID) async throws {
        do {
            _ = try await client
                .from(favoritesTable)
                .delete()
                .eq("id", value: id.uuidString)
                .execute()
        } catch {
            throw mapError(error)
        }
    }

    private func currentUserId() throws -> UUID {
        guard let user = client.auth.currentUser else {
            throw AppError.supabase("No authenticated user.")
        }
        return user.id
    }

    func currentUserIdOrNil() -> UUID? {
        client.auth.currentUser?.id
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

    private static func parseDate(_ value: String?) -> Date? {
        guard let value else { return nil }
        if let date = iso8601WithFractional.date(from: value) {
            return date
        }
        if let date = iso8601.date(from: value) {
            return date
        }
        return nil
    }

    private static let iso8601WithFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let iso8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}
