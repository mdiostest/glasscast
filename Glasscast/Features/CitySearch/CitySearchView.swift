
import SwiftUI

struct CitySearchView: View {
    let onCitySelected: (CitySearchViewModel.Result) -> Void
    let onBack: () -> Void

    @State private var searchText = ""
    @State private var didAttemptSave = false
    @StateObject private var viewModel = CitySearchViewModel()
    @StateObject private var favoritesViewModel = FavoritesViewModel()

    private let trendingCities: [CitySearchViewModel.Result] = [
        CitySearchViewModel.Result(name: "Tokyo", region: "Japan", lat: 35.6762, lon: 139.6503, temperature: 26, condition: "Clear", iconName: "sun.max.fill"),
        CitySearchViewModel.Result(name: "Paris", region: "France", lat: 48.8566, lon: 2.3522, temperature: 19, condition: "Cloudy", iconName: "cloud.fill"),
        CitySearchViewModel.Result(name: "New York", region: "United States", lat: 40.7128, lon: -74.0060, temperature: 21, condition: "Windy", iconName: "wind"),
        CitySearchViewModel.Result(name: "Berlin", region: "Germany", lat: 52.5200, lon: 13.4050, temperature: 17, condition: "Rain", iconName: "cloud.rain.fill")
    ]

    var body: some View {
        ZStack {
            GlasscastBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    searchBar

                    if didAttemptSave, let error = favoritesViewModel.error {
                        Text(errorMessage(for: error))
                            .font(.footnote)
                            .foregroundColor(.red)
                    }

                    if let error = viewModel.error, viewModel.results.isEmpty, !searchText.isEmpty {
                        Text(searchErrorMessage(for: error))
                            .font(.footnote)
                            .foregroundColor(.red)
                    }

                    resultsSection
                    worldViewSection
                    trendingSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .task { await favoritesViewModel.loadFavorites() }
        .task(id: searchText) { await viewModel.search(query: searchText) }
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }

            Spacer()

            Text("City Search")
                .font(.headline)

            Spacer()

            Button(action: {}) {
                Image(systemName: "ellipsis")
                    .font(.headline)
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }
        }
        .foregroundColor(.white)
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.7))

            TextField("Search", text: $searchText)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .foregroundColor(.white)

            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .glassEffect(cornerRadius: 20)
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("RESULTS")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
                Spacer()
                Text("\(viewModel.results.count) Found")
                    .font(.caption)
                    .foregroundColor(.blue)
            }

            VStack(spacing: 12) {
                ForEach(viewModel.results) { city in
                    CitySearchResultRow(
                        city: city,
                        isFavorite: isFavorite(city),
                        onSelect: { handleSelect(city) },
                        onFavorite: { toggleFavorite(city) }
                    )
                }

                if viewModel.results.isEmpty {
                    Text("No results")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
    }

    private var worldViewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("WORLD VIEW")
                .font(.caption)
                .foregroundColor(.white.opacity(0.5))

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.black.opacity(0.35))
                    .overlay(
                        LinearGradient(
                            colors: [Color.white.opacity(0.06), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .glassEffect(cornerRadius: 18)

                VStack(spacing: 12) {
                    Image(systemName: "globe.europe.africa.fill")
                        .font(.title)
                        .foregroundColor(.white.opacity(0.35))

                    Button("Current Location") {}
                        .font(.footnote)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(Capsule().fill(Color.white.opacity(0.15)))
                }
                .padding(.vertical, 24)
            }
            .frame(height: 180)
        }
    }

    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TRENDING NOW")
                .font(.caption)
                .foregroundColor(.white.opacity(0.5))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(trendingCities) { city in
                        Button(action: { handleSelect(city) }) {
                            Text(city.name)
                                .font(.footnote)
                                .foregroundColor(.white)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(Capsule().fill(Color.white.opacity(0.08)))
                        }
                    }
                }
            }
        }
    }

    private func handleSelect(_ city: CitySearchViewModel.Result) {
        onCitySelected(city)
    }

    private func toggleFavorite(_ city: CitySearchViewModel.Result) {
        guard !isFavorite(city) else { return }
        didAttemptSave = true
        Task {
            await favoritesViewModel.addFavoriteCity(name: city.name, lat: city.lat, lon: city.lon)
            didAttemptSave = favoritesViewModel.error != nil
        }
    }

    private func isFavorite(_ city: CitySearchViewModel.Result) -> Bool {
        favoritesViewModel.favorites.contains {
            $0.cityName == city.name && $0.lat == city.lat && $0.lon == city.lon
        }
    }

    private func errorMessage(for error: AppError) -> String {
        switch error {
        case .configurationMissing(let detail):
            return "Favorites aren't configured (\(detail))."
        case .network:
            return "Couldn't save the city. Check your connection."
        case .supabase(let message):
            let lower = message.lowercased()
            if lower.contains("not authenticated") || lower.contains("jwt") {
                return "Sign in to save favorites."
            }
            if lower.contains("row-level security") || lower.contains("policy") {
                return "Favorites are blocked by Supabase RLS policy."
            }
            return "Couldn't save the city. Check Supabase setup."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }

    private func searchErrorMessage(for error: AppError) -> String {
        switch error {
        case .configurationMissing(let detail):
            return "Search isn't configured (\(detail))."
        case .network:
            return "Couldn't load cities. Check your connection."
        case .supabase:
            return "Couldn't load cities. Please try again."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}

private struct CitySearchResultRow: View {
    let city: CitySearchViewModel.Result
    let isFavorite: Bool
    let onSelect: () -> Void
    let onFavorite: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.08))
                Image(systemName: city.iconName ?? "cloud.fill")
                    .font(.title3)
                    .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(city.name)
                    .font(.headline)
                    .foregroundColor(.white)
                Text("\(city.region) • \(city.condition ?? "—")")
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            Text(city.temperature.map { "\($0)°" } ?? "--°")
                .font(.title3)
                .foregroundColor(.white)

            Button(action: onFavorite) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(isFavorite ? .blue : .white.opacity(0.6))
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .glassEffect(cornerRadius: 20)
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
    }
}
