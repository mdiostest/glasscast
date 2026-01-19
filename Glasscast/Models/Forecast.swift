import Foundation

struct Forecast: Codable {
    let date: Date
    let high: Double
    let low: Double
    let condition: String

    init(date: Date, high: Double, low: Double, condition: String) {
        self.date = date
        self.high = high
        self.low = low
        self.condition = condition
    }

    private enum CodingKeys: String, CodingKey {
        case date = "dt"
        case temperature = "temp"
        case weather
    }

    private struct Temperature: Codable {
        let min: Double
        let max: Double
    }

    private struct WeatherCondition: Codable {
        let description: String
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        let timestamp = try container.decode(TimeInterval.self, forKey: .date)
        date = Date(timeIntervalSince1970: timestamp)

        let temperature = try container.decode(Temperature.self, forKey: .temperature)
        high = temperature.max
        low = temperature.min

        let conditions = try container.decode([WeatherCondition].self, forKey: .weather)
        condition = conditions.first?.description ?? "Unknown"
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(date.timeIntervalSince1970, forKey: .date)
        try container.encode(Temperature(min: low, max: high), forKey: .temperature)
        try container.encode([WeatherCondition(description: condition)], forKey: .weather)
    }
}
