import Foundation

final class GeocodingService {
    struct City: Decodable {
        let name: String
        let lat: Double
        let lon: Double
        let country: String
        let state: String?

        var region: String {
            if let state, !state.isEmpty {
                return "\(state), \(country)"
            }
            return country
        }
    }

    private let session: URLSession
    private let apiKey: String
    private let baseURL = URL(string: "https://api.openweathermap.org/geo/1.0/direct")!

    init(session: URLSession = .shared) throws {
        self.session = session
        self.apiKey = try Self.loadAPIKey()
    }

    func searchCity(query: String, limit: Int = 5) async throws -> [City] {
        let url = try buildURL(query: query, limit: limit)
        let data = try await fetchData(from: url)

        do {
            return try JSONDecoder().decode([City].self, from: data)
        } catch {
            throw AppError.unknown("Failed to decode city search response.")
        }
    }

    private func buildURL(query: String, limit: Int) throws -> URL {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else {
            throw AppError.unknown("Invalid city search URL.")
        }
        return url
    }

    private func fetchData(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            if let bodyString = String(data: data, encoding: .utf8) {
                print("Geocoding API error response: \(bodyString)")
            }
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw AppError.network("City search error (status \(statusCode)).")
        }

        return data
    }

    private static func loadAPIKey() throws -> String {
        guard let apiKey = configValue(for: "WEATHER_API_KEY") else {
            throw AppError.configurationMissing("WEATHER_API_KEY")
        }
        return apiKey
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
