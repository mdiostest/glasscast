import Foundation

final class WeatherService {
    private struct CurrentWeatherResponse: Decodable {
        let coord: Coordinates
        let weather: [WeatherCondition]
        let main: MainInfo
        let name: String
    }

    private struct Coordinates: Decodable {
        let lon: Double
        let lat: Double
    }

    private struct WeatherCondition: Decodable {
        let id: Int
        let main: String
        let description: String
        let icon: String
    }

    private struct MainInfo: Decodable {
        let temp: Double
        let feelsLike: Double
        let humidity: Int

        private enum CodingKeys: String, CodingKey {
            case temp
            case feelsLike = "feels_like"
            case humidity
        }
    }

    private struct ForecastResponse: Decodable {
        let list: [ForecastItem]
    }

    private struct ForecastItem: Decodable {
        let dt: TimeInterval
        let main: ForecastMain
        let weather: [WeatherCondition]
    }

    private struct ForecastMain: Decodable {
        let temp: Double
        let tempMin: Double
        let tempMax: Double

        private enum CodingKeys: String, CodingKey {
            case temp
            case tempMin = "temp_min"
            case tempMax = "temp_max"
        }
    }

    private let session: URLSession
    private let apiKey: String
    private let baseURL = URL(string: "https://api.openweathermap.org/data/2.5/weather")!
    private let forecastURL = URL(string: "https://api.openweathermap.org/data/2.5/forecast")!

    init(session: URLSession = .shared) throws {
        self.session = session
        self.apiKey = try Self.loadAPIKey()
    }

    func fetchWeather(lat: Double, lon: Double) async throws -> (Weather, [Forecast]) {
        do {
            let url = try buildURL(lat: lat, lon: lon)
            let data = try await fetchData(from: url)
            let decoded: CurrentWeatherResponse

            do {
                decoded = try JSONDecoder().decode(CurrentWeatherResponse.self, from: data)
            } catch {
                throw AppError.unknown("Failed to decode current weather response.")
            }

            let condition = decoded.weather.first?.description ?? "Unknown"
            let weather = Weather(temperature: decoded.main.temp, condition: condition, date: Date())

            let forecastURL = try buildForecastURL(lat: lat, lon: lon)
            let forecastData = try await fetchData(from: forecastURL)
            let forecastDecoded: ForecastResponse

            do {
                forecastDecoded = try JSONDecoder().decode(ForecastResponse.self, from: forecastData)
            } catch {
                throw AppError.unknown("Failed to decode forecast response.")
            }

            let forecasts = mapForecasts(from: forecastDecoded.list)
            return (weather, forecasts)
        } catch {
            throw mapError(error)
        }
    }

    func fetchCurrentWeather(lat: Double, lon: Double) async throws -> Weather {
        do {
            let url = try buildURL(lat: lat, lon: lon)
            let data = try await fetchData(from: url)
            let decoded: CurrentWeatherResponse

            do {
                decoded = try JSONDecoder().decode(CurrentWeatherResponse.self, from: data)
            } catch {
                throw AppError.unknown("Failed to decode current weather response.")
            }

            let condition = decoded.weather.first?.description ?? "Unknown"
            return Weather(temperature: decoded.main.temp, condition: condition, date: Date())
        } catch {
            throw mapError(error)
        }
    }

    private func buildURL(lat: Double, lon: Double) throws -> URL {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "lat", value: String(lat)),
            URLQueryItem(name: "lon", value: String(lon)),
            URLQueryItem(name: "units", value: "metric"),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else {
            throw AppError.unknown("Invalid weather URL.")
        }

        return url
    }

    private func buildForecastURL(lat: Double, lon: Double) throws -> URL {
        var components = URLComponents(url: forecastURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "lat", value: String(lat)),
            URLQueryItem(name: "lon", value: String(lon)),
            URLQueryItem(name: "units", value: "metric"),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else {
            throw AppError.unknown("Invalid forecast URL.")
        }

        return url
    }

    private func fetchData(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            if let bodyString = String(data: data, encoding: .utf8) {
                print("Weather API error response: \(bodyString)")
            }
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            let message: String
            switch statusCode {
            case 401:
                message = "Invalid OpenWeather API key."
            case 429:
                message = "OpenWeather rate limit exceeded. Try again later."
            default:
                message = "Weather service error (status \(statusCode))."
            }
            throw AppError.network(message)
        }

        return data
    }

    private func mapForecasts(from items: [ForecastItem]) -> [Forecast] {
        var results: [Forecast] = []
        var seenDays = Set<Date>()
        let calendar = Calendar.current

        for item in items {
            let date = Date(timeIntervalSince1970: item.dt)
            let day = calendar.startOfDay(for: date)

            guard !seenDays.contains(day) else { continue }
            seenDays.insert(day)

            let condition = item.weather.first?.description ?? "Unknown"
            let forecast = Forecast(date: day, high: item.main.tempMax, low: item.main.tempMin, condition: condition)
            results.append(forecast)

            if results.count == 5 {
                break
            }
        }

        return results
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

    private func mapError(_ error: Error) -> AppError {
        if let appError = error as? AppError {
            return appError
        }
        if let urlError = error as? URLError {
            return .network(urlError.localizedDescription)
        }
        if error is DecodingError {
            return .unknown("Failed to decode weather response.")
        }
        return .unknown(error.localizedDescription)
    }
}
