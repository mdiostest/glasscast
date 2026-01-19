import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var state: ViewState<(Weather, [Forecast])> = .idle
    @Published private(set) var cityName: String = "San Francisco"

    private let weatherService: WeatherService?
    private let userDefaults: UserDefaults
    private let unitKey = "temperatureUnit"
    private var currentCoordinates: (lat: Double, lon: Double) = (37.7749, -122.4194)

    init(
        weatherService: WeatherService? = nil,
        userDefaults: UserDefaults = .standard
    ) {
        self.userDefaults = userDefaults
        do {
            self.weatherService = try weatherService ?? WeatherService()
        } catch {
            self.weatherService = nil
            self.state = .failure(error as? AppError ?? .unknown(error.localizedDescription))
            return
        }

        Task {
            await fetchInitialWeather()
        }
    }

    func fetchInitialWeather() async {
        cityName = "San Francisco"
        currentCoordinates = (37.7749, -122.4194)
        await fetchWeather(lat: 37.7749, lon: -122.4194)
    }

    func selectCity(name: String, lat: Double, lon: Double) async {
        cityName = name
        currentCoordinates = (lat, lon)
        await fetchWeather(lat: lat, lon: lon)
    }

    func refreshWeather() async {
        await fetchWeather(lat: currentCoordinates.lat, lon: currentCoordinates.lon)
    }

    func fetchWeather(lat: Double, lon: Double) async {
        guard let weatherService else {
            state = .failure(.configurationMissing("WEATHER_API_KEY"))
            return
        }

        let previousState = state
        state = .loading

        do {
            let result = try await weatherService.fetchWeather(lat: lat, lon: lon)
            state = .success(applyUnitConversion(to: result))
        } catch {
            if isCancellation(error) || Task.isCancelled {
                state = previousState
                return
            }
            state = .failure(error as? AppError ?? .unknown(error.localizedDescription))
        }
    }

    private enum TemperatureUnit: String {
        case celsius
        case fahrenheit
    }

    private func applyUnitConversion(to result: (Weather, [Forecast])) -> (Weather, [Forecast]) {
        guard currentUnit() == .fahrenheit else {
            return result
        }

        let weather = result.0
        let convertedWeather = Weather(
            temperature: toFahrenheit(weather.temperature),
            condition: weather.condition,
            date: weather.date
        )

        let convertedForecast = result.1.map { item in
            Forecast(
                date: item.date,
                high: toFahrenheit(item.high),
                low: toFahrenheit(item.low),
                condition: item.condition
            )
        }

        return (convertedWeather, convertedForecast)
    }

    private func currentUnit() -> TemperatureUnit {
        guard let rawValue = userDefaults.string(forKey: unitKey),
              let unit = TemperatureUnit(rawValue: rawValue)
        else {
            return .celsius
        }
        return unit
    }

    private func toFahrenheit(_ celsius: Double) -> Double {
        (celsius * 9 / 5) + 32
    }

    private func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError {
            return true
        }
        if let appError = error as? AppError {
            switch appError {
            case .network(let message):
                let lower = message.lowercased()
                return lower.contains("cancelled") || lower.contains("canceled")
            default:
                return false
            }
        }
        return false
    }
}
