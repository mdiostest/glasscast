import SwiftUI
import Combine

struct HomeView: View {
    @StateObject private var viewModelHolder: HomeViewModelHolder

    @State private var showContent = false

    init(viewModel: HomeViewModel? = nil) {
        _viewModelHolder = StateObject(wrappedValue: HomeViewModelHolder(model: viewModel))
    }

    var body: some View {
        homeContent
    }

    private var homeContent: some View {
        ZStack {
            GlasscastBackground()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    content
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .scrollBounceBehavior(.always)
            .refreshable {
                withAnimation(.easeOut(duration: 0.3)) {
                    showContent = false
                }
                if let viewModel {
                    await viewModel.refreshWeather()
                }
                withAnimation(.easeOut(duration: 0.3)) {
                    showContent = true
                }
            }
        }
        .task {
            if viewModel == nil {
                await MainActor.run {
                    viewModelHolder.setModel(HomeViewModel())
                }
            }
        }
        .task {
            await viewModel?.fetchInitialWeather()
        }
        .onChange(of: isSuccess) { _, success in
            withAnimation(.easeOut(duration: 0.3)) {
                showContent = success
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let viewModel {
            switch viewModel.state {
            case .idle, .loading:
                Text("Loading weather...")
                    .foregroundColor(.white.opacity(0.7))
            case .failure(let error):
                Text(errorMessage(for: error))
                    .font(.footnote)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.leading)
            case .success(let payload):
                let weather = payload.0
                let forecast = payload.1
                VStack(spacing: 24) {
                    VStack(spacing: 6) {
                        Text(temperatureText(weather.temperature))
                            .font(.system(size: 84, weight: .light))
                            .foregroundColor(.white)
                        Text(weather.condition.capitalized)
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.85))
                        Text(highLowText(from: forecast))
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("5-DAY FORECAST")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                            Spacer()
                            Image(systemName: "calendar")
                                .foregroundColor(.white.opacity(0.6))
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(forecast.prefix(5), id: \.date) { day in
                                    VStack(spacing: 8) {
                                        Text(day.date, format: .dateTime.weekday(.abbreviated))
                                            .font(.subheadline.weight(.semibold))
                                        Image(systemName: "cloud.fill")
                                            .font(.title3)
                                        Text(temperatureText(day.high))
                                            .font(.headline)
                                        Text(temperatureText(day.low))
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    .frame(width: 90, height: 140)
                                    .glassEffect(cornerRadius: 18)
                                }
                            }
                        }
                    }

                    VStack(spacing: 14) {
                        HStack(spacing: 14) {
                            statCard(title: "WIND", value: "12 mph", icon: "wind")
                            statCard(title: "HUMIDITY", value: "42%", icon: "drop.fill")
                        }
                        HStack(spacing: 14) {
                            statCard(title: "UV INDEX", value: "4 Low", icon: "sun.max.fill")
                            statCard(title: "VISIBILITY", value: "10 mi", icon: "eye.fill")
                        }
                    }
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 8)
            }
        } else {
            Text("Loading weather...")
                .foregroundColor(.white.opacity(0.7))
        }
    }

    private var isSuccess: Bool {
        if case .success = viewModel?.state {
            return true
        }
        return false
    }

    private var viewModel: HomeViewModel? {
        viewModelHolder.model
    }

    private func temperatureText(_ value: Double) -> String {
        String(format: "%.0f°", value)
    }

    private func highLowText(from forecast: [Forecast]) -> String {
        guard let today = forecast.first else {
            return "H: --  L: --"
        }
        return "H: \(temperatureText(today.high))  L: \(temperatureText(today.low))"
    }

    private func errorMessage(for error: AppError) -> String {
        switch error {
        case .configurationMissing(let detail):
            return "Weather service isn't configured (\(detail))."
        case .network(let message):
            return message.isEmpty ? "Couldn't load weather. Check your connection." : message
        case .supabase:
            return "Weather service error. Please try again."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }

    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "location.fill")
                    .font(.caption)
                Text(viewModel?.cityName.uppercased() ?? "LOADING")
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(.white.opacity(0.85))

            Spacer()

            Button(action: {}) {
                Image(systemName: "magnifyingglass")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }
        }
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            Text(value)
                .font(.title3.weight(.semibold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 90, alignment: .leading)
        .padding(14)
        .glassEffect(cornerRadius: 18)
    }
}

private final class HomeViewModelHolder: ObservableObject {
    @Published private(set) var model: HomeViewModel?
    private var cancellable: AnyCancellable?

    init(model: HomeViewModel? = nil) {
        if let model {
            setModel(model)
        }
    }

    func setModel(_ model: HomeViewModel) {
        self.model = model
        cancellable = model.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
    }
}
