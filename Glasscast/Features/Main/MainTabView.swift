import SwiftUI

struct MainTabView: View {
    private enum Tab {
        case home
        case search
        case settings
    }

    let onSignedOut: () -> Void
    @StateObject private var homeViewModel: HomeViewModel
    @State private var selectedTab: Tab = .home
    @State private var tabContentVisible = true

    init(onSignedOut: @escaping () -> Void) {
        self.onSignedOut = onSignedOut
        _homeViewModel = StateObject(wrappedValue: HomeViewModel())
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: homeViewModel)
                .opacity(tabContentVisible ? 1 : 0)
                .tag(Tab.home)
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            CitySearchView(
                onCitySelected: { result in
                Task {
                    await homeViewModel.selectCity(name: result.name, lat: result.lat, lon: result.lon)
                }
            },
                onBack: { switchToHome() }
            )
                .opacity(tabContentVisible ? 1 : 0)
                .tag(Tab.search)
                .tabItem {
                    Label("City Search", systemImage: "magnifyingglass")
                }

            SettingsView(onSignedOut: onSignedOut, onDone: { switchToHome() })
                .opacity(tabContentVisible ? 1 : 0)
                .tag(Tab.settings)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .onChange(of: selectedTab) { _, _ in
            tabContentVisible = false
            withAnimation(.easeOut(duration: 0.3)) {
                tabContentVisible = true
            }
        }
    }

    private func switchToHome() {
        withAnimation(.easeOut(duration: 0.25)) {
            selectedTab = .home
        }
    }
}
