import Foundation
import Combine

@MainActor
final class CitySearchViewModel: ObservableObject {
    struct Result: Identifiable, Hashable {
        let name: String
        let region: String
        let lat: Double
        let lon: Double
        var temperature: Int?
        var condition: String?
        var iconName: String?

        var id: String {
            "\(name)-\(lat)-\(lon)"
        }
    }

    @Published private(set) var results: [Result] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: AppError?

    private let geocodingService: GeocodingService?
    private let weatherService: WeatherService?

    init(
        geocodingService: GeocodingService? = nil,
        weatherService: WeatherService? = nil
    ) {
        do {
            self.geocodingService = try geocodingService ?? GeocodingService()
        } catch {
            self.geocodingService = nil
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
        }

        do {
            self.weatherService = try weatherService ?? WeatherService()
        } catch {
            self.weatherService = nil
        }
    }

    func search(query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else {
            results = []
            error = nil
            return
        }

        guard let geocodingService else {
            error = .configurationMissing("WEATHER_API_KEY")
            results = []
            return
        }

        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let cities = try await geocodingService.searchCity(query: trimmed, limit: 8)
            if Task.isCancelled { return }
            results = cities.map {
                Result(
                    name: $0.name,
                    region: $0.region,
                    lat: $0.lat,
                    lon: $0.lon,
                    temperature: nil,
                    condition: nil,
                    iconName: "cloud.fill"
                )
            }

            error = nil
            await enrichResultsWithWeather()
        } catch {
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
            results = []
        }
    }

    private func enrichResultsWithWeather() async {
        guard let weatherService else { return }

        for index in results.indices {
            if Task.isCancelled { return }
            let item = results[index]
            do {
                let weather = try await weatherService.fetchCurrentWeather(lat: item.lat, lon: item.lon)
                if Task.isCancelled { return }
                results[index].temperature = Int(weather.temperature.rounded())
                results[index].condition = weather.condition.capitalized
                results[index].iconName = iconName(for: weather.condition)
            } catch {
                continue
            }
        }
    }

    private func iconName(for condition: String) -> String {
        let lower = condition.lowercased()
        if lower.contains("rain") { return "cloud.rain.fill" }
        if lower.contains("cloud") { return "cloud.fill" }
        if lower.contains("clear") { return "sun.max.fill" }
        if lower.contains("storm") { return "cloud.bolt.rain.fill" }
        if lower.contains("snow") { return "snow" }
        return "cloud.fill"
    }
}
