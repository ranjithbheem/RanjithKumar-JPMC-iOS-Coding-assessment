import SwiftUI

// MARK: - Weather View (SwiftUI)
struct WeatherView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @State private var searchText = ""
    @State private var showLocationAlert = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    TextField("Enter city name", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                    
                    Button(action: performSearch) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .padding(.trailing, 16)
                }
                .padding(.top, 8)
                
                // Location Button
                Button(action: { viewModel.requestLocationPermission() }) {
                    HStack {
                        Image(systemName: "location.fill")
                        Text(viewModel.hasLocationPermission ? "Use My Location" : "Enable Location")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.blue)
                }
                .padding(.vertical, 8)
                
                // Main Content
                ScrollView {
                    VStack(spacing: 16) {
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.top, 40)
                        } else if let error = viewModel.error {
                            ErrorView(error: error)
                                .padding(.horizontal)
                        } else if let weather = viewModel.weather {
                            WeatherDetailView(weather: weather)
                        } else {
                            EmptyStateView()
                                .padding(.horizontal)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Weather")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            // Load last searched city
            viewModel.loadLastSearchedCity()
        }
    }
    
    private func performSearch() {
        let city = searchText.trimmingCharacters(in: .whitespaces)
        guard !city.isEmpty else { return }
        
        viewModel.searchWeather(city: city)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Weather Detail View
struct WeatherDetailView: View {
    let weather: DisplayWeather
    @State private var weatherIcon: UIImage?
    
    var body: some View {
        VStack(spacing: 16) {
            // Weather Icon
            if let icon = weatherIcon {
                Image(uiImage: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
            } else {
                Image(systemName: "cloud.sun")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                    .onAppear {
                        loadWeatherIcon()
                    }
            }
            
            // Temperature and Description
            VStack(spacing: 4) {
                Text(String(format: "%.0f°C", weather.temperature))
                    .font(.system(size: 48, weight: .bold))
                
                Text(weather.description.capitalized)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.secondary)
                
                Text("\(weather.cityName), \(weather.country)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.tertiary)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .padding(.vertical, 8)
            
            // Details Grid
            VStack(spacing: 12) {
                DetailRow(title: "Feels Like", value: String(format: "%.0f°C", weather.feelsLike))
                DetailRow(title: "Humidity", value: String(format: "%d%%", weather.humidity))
                DetailRow(title: "Pressure", value: String(format: "%d hPa", weather.pressure))
                DetailRow(title: "Wind Speed", value: String(format: "%.1f m/s", weather.windSpeed))
                DetailRow(title: "Min/Max", value: String(format: "%.0f°C / %.0f°C", weather.tempMin, weather.tempMax))
            }
        }
    }
    
    private func loadWeatherIcon() {
        Task {
            do {
                let apiService = WeatherAPIService()
                let imageData = try await apiService.fetchWeatherIcon(weather.iconCode)
                await MainActor.run {
                    weatherIcon = UIImage(data: imageData)
                }
            } catch {
                print("Failed to load icon: \(error)")
            }
        }
    }
}

// MARK: - Detail Row Component
struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Error View
struct ErrorView: View {
    let error: WeatherError
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 32))
                .foregroundColor(.red)
            
            Text("Error")
                .font(.system(size: 16, weight: .semibold))
            
            Text(error.errorDescription ?? "An error occurred")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "cloud.sun")
                .font(.system(size: 48))
                .foregroundColor(.blue)
            
            Text("Search for a City")
                .font(.system(size: 18, weight: .semibold))
            
            Text("Enter a US city name to get started")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - Preview
#Preview {
    let mockViewModel = WeatherViewModel(
        apiService: WeatherAPIService(),
        locationService: LocationService.shared,
        persistenceService: PersistenceService()
    )
    
    return WeatherView(viewModel: mockViewModel)
}
