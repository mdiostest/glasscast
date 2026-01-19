import Foundation

struct FavoriteCity: Identifiable, Codable, Equatable {
    let id: UUID
    let cityName: String
    let lat: Double
    let lon: Double
    let createdAt: Date?
}
