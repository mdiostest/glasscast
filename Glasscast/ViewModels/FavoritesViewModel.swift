import Foundation
import Combine

@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published private(set) var favorites: [FavoriteCity] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: AppError?

    private let supabaseService: SupabaseService?

    init(supabaseService: SupabaseService? = nil) {
        do {
            self.supabaseService = try supabaseService ?? SupabaseService()
        } catch {
            self.supabaseService = nil
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
        }
    }

    func loadFavorites() async {
        guard let supabaseService else {
            error = .configurationMissing("SUPABASE_URL or SUPABASE_ANON_KEY")
            return
        }

        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            favorites = try await supabaseService.fetchFavoriteCities()
        } catch {
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
        }
    }

    func addFavoriteCity(name: String, lat: Double, lon: Double) async {
        guard let supabaseService else {
            error = .configurationMissing("SUPABASE_URL or SUPABASE_ANON_KEY")
            return
        }

        if favorites.contains(where: { $0.cityName == name && $0.lat == lat && $0.lon == lon }) {
            error = nil
            return
        }

        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            if supabaseService.currentUserIdOrNil() == nil {
                error = .supabase("Not authenticated.")
                return
            }
            try await supabaseService.addFavoriteCity(name: name, lat: lat, lon: lon)
            favorites = try await supabaseService.fetchFavoriteCities()
        } catch {
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
        }
    }

    func deleteFavoriteCity(_ favorite: FavoriteCity) async {
        guard let supabaseService else {
            error = .configurationMissing("SUPABASE_URL or SUPABASE_ANON_KEY")
            return
        }

        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            try await supabaseService.deleteFavoriteCity(id: favorite.id)
            favorites = try await supabaseService.fetchFavoriteCities()
        } catch {
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
        }
    }
}
