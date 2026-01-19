import Foundation
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    enum TemperatureUnit: String {
        case celsius
        case fahrenheit
    }

    @Published private(set) var selectedUnit: TemperatureUnit
    @Published private(set) var error: AppError?

    private let authService: AuthService?
    private let userDefaults: UserDefaults
    private let unitKey = "temperatureUnit"

    init(
        authService: AuthService? = nil,
        userDefaults: UserDefaults = .standard
    ) {
        self.userDefaults = userDefaults
        self.selectedUnit = Self.loadUnit(from: userDefaults)

        do {
            self.authService = try authService ?? AuthService()
        } catch {
            self.authService = nil
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
        }
    }

    func toggleUnit() {
        let newUnit: TemperatureUnit = selectedUnit == .celsius ? .fahrenheit : .celsius
        selectedUnit = newUnit
        userDefaults.set(newUnit.rawValue, forKey: unitKey)
    }

    func signOut() async {
        guard let authService else {
            error = .configurationMissing("SUPABASE_URL or SUPABASE_ANON_KEY")
            return
        }

        do {
            try await authService.signOut()
            error = nil
        } catch {
            self.error = error as? AppError ?? .unknown(error.localizedDescription)
        }
    }

    private static func loadUnit(from defaults: UserDefaults) -> TemperatureUnit {
        guard
            let rawValue = defaults.string(forKey: "temperatureUnit"),
            let unit = TemperatureUnit(rawValue: rawValue)
        else {
            return .celsius
        }
        return unit
    }
}
