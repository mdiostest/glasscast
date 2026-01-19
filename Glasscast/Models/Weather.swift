import Foundation

struct Weather: Codable {
    let temperature: Double
    let condition: String
    let date: Date

    init(temperature: Double, condition: String, date: Date) {
        self.temperature = temperature
        self.condition = condition
        self.date = date
    }

    private enum CodingKeys: String, CodingKey {
        case temperature = "temp"
        case weather
        case date = "dt"
    }

    private struct WeatherCondition: Codable {
        let description: String
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        temperature = try container.decode(Double.self, forKey: .temperature)

        let conditions = try container.decode([WeatherCondition].self, forKey: .weather)
        condition = conditions.first?.description ?? "Unknown"

        let timestamp = try container.decode(TimeInterval.self, forKey: .date)
        date = Date(timeIntervalSince1970: timestamp)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(temperature, forKey: .temperature)
        try container.encode([WeatherCondition(description: condition)], forKey: .weather)
        try container.encode(date.timeIntervalSince1970, forKey: .date)
    }
}
