
import SwiftUI

struct SettingsView: View {
    let onSignedOut: () -> Void
    let onDone: () -> Void

    @StateObject private var viewModel = SettingsViewModel()
    @State private var isSigningOut = false
    @State private var glassIntensity = 0.85

    var body: some View {
        ZStack {
            GlasscastBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    Text("UNITS")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))

                    unitsCard

                    Text("APPEARANCE")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))

                    appearanceCard

                    Text("SUBSCRIPTION")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))

                    subscriptionCard

                    if let error = viewModel.error {
                        Text(errorMessage(for: error))
                            .font(.footnote)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                    }

                    Button(action: {
                        Task {
                            isSigningOut = true
                            await viewModel.signOut()
                            isSigningOut = false
                            if viewModel.error == nil {
                                onSignedOut()
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "arrow.right.square")
                            Text("Sign Out")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.red.opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.red.opacity(0.5))
                        )
                        .foregroundColor(.red)
                    }
                    .disabled(isSigningOut)
                    .padding(.top, 8)

                    VStack(spacing: 8) {
                        Text("Glasscast Version 2.4.1 (Build 890)")
                        Text("PRIVACY POLICY  •  TERMS OF SERVICE")
                    }
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.45))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
        }
    }

    private var temperatureBinding: Binding<SettingsViewModel.TemperatureUnit> {
        Binding(
            get: { viewModel.selectedUnit },
            set: { newValue in
                if newValue != viewModel.selectedUnit {
                    viewModel.toggleUnit()
                }
            }
        )
    }

    private var header: some View {
        HStack {
            Spacer()
            Text("Settings")
                .font(.headline)
                .foregroundColor(.white)
            Spacer()
            Button("Done", action: onDone)
                .foregroundColor(.blue)
        }
    }

    private var unitsCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                iconCircle(systemName: "thermometer", color: .blue)
                Text("Temperature Units")
                    .foregroundColor(.white)
                Spacer()
                unitToggle
            }
            .padding(.vertical, 14)

            Divider().overlay(Color.white.opacity(0.08))

            HStack(spacing: 12) {
                iconCircle(systemName: "wind", color: .teal)
                Text("Wind Speed")
                    .foregroundColor(.white)
                Spacer()
                Text("km/h")
                    .foregroundColor(.white.opacity(0.6))
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(.vertical, 14)

            Divider().overlay(Color.white.opacity(0.08))

            HStack(spacing: 12) {
                iconCircle(systemName: "gauge", color: .purple)
                Text("Pressure")
                    .foregroundColor(.white)
                Spacer()
                Text("hPa")
                    .foregroundColor(.white.opacity(0.6))
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(.vertical, 14)
        }
        .padding(.horizontal, 16)
        .glassEffect(cornerRadius: 22)
    }

    private var appearanceCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Glass Intensity")
                    .foregroundColor(.white)
                Spacer()
                Text("\(Int(glassIntensity * 100))%")
                    .foregroundColor(.blue)
            }

            Slider(value: $glassIntensity, in: 0.3...1.0)
                .tint(.blue)

            HStack(spacing: 12) {
                iconCircle(systemName: "paintpalette.fill", color: .yellow)
                Text("Visual Theme")
                    .foregroundColor(.white)
                Spacer()
                Text("Liquid Glass")
                    .foregroundColor(.white.opacity(0.6))
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.4))
            }
        }
        .padding(16)
        .glassEffect(cornerRadius: 22)
    }

    private var subscriptionCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.8))
                Image(systemName: "rosette")
                    .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text("Glasscast Pro")
                    .foregroundColor(.white)
                Text("Active until Oct 2025")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            Button("Manage") {}
                .font(.footnote.weight(.semibold))
                .foregroundColor(.blue)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.white.opacity(0.1)))
        }
        .padding(16)
        .glassEffect(cornerRadius: 22)
    }

    private var unitToggle: some View {
        HStack(spacing: 0) {
            Button("°C") {
                if viewModel.selectedUnit != .celsius {
                    viewModel.toggleUnit()
                }
            }
            .frame(width: 36, height: 28)
            .background(viewModel.selectedUnit == .celsius ? Color.blue : Color.clear)
            .foregroundColor(viewModel.selectedUnit == .celsius ? .white : .white.opacity(0.6))
            .clipShape(Capsule())

            Button("°F") {
                if viewModel.selectedUnit != .fahrenheit {
                    viewModel.toggleUnit()
                }
            }
            .frame(width: 36, height: 28)
            .background(viewModel.selectedUnit == .fahrenheit ? Color.blue : Color.clear)
            .foregroundColor(viewModel.selectedUnit == .fahrenheit ? .white : .white.opacity(0.6))
            .clipShape(Capsule())
        }
        .padding(4)
        .background(Capsule().fill(Color.white.opacity(0.08)))
    }

    private func iconCircle(systemName: String, color: Color) -> some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.2))
            Image(systemName: systemName)
                .foregroundColor(color)
        }
        .frame(width: 36, height: 36)
    }

    private func errorMessage(for error: AppError) -> String {
        switch error {
        case .configurationMissing(let detail):
            return "Sign out isn't configured (\(detail))."
        case .network:
            return "Couldn't sign out. Check your connection."
        case .supabase:
            return "Couldn't sign out. Please try again."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}
