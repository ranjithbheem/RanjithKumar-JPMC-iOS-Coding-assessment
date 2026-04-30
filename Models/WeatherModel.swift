import Foundation

// MARK: - Weather Data Models
/// Represents the weather information for a city
struct WeatherResponse: Codable {
    let coord: Coordinate
    let weather: [Weather]
    let main: MainWeatherData
    let wind: Wind
    let clouds: Clouds
    let dt: Int
    let sys: SystemData
    let timezone: Int
    let id: Int
    let name: String
    let cod: Int
    
    enum CodingKeys: String, CodingKey {
        case coord, weather, main, wind, clouds, dt, sys, timezone, id, name, cod
    }
}

/// Geographic coordinates
struct Coordinate: Codable {
    let lon: Double
    let lat: Double
}

/// Weather condition information
struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
}

/// Main weather data including temperature and pressure
struct MainWeatherData: Codable {
    let temp: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let pressure: Int
    let humidity: Int
    
    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure
        case humidity
    }
}

/// Wind speed information
struct Wind: Codable {
    let speed: Double
    let deg: Int?
    let gust: Double?
}

/// Cloud coverage information
struct Clouds: Codable {
    let all: Int
}

/// System data including sunrise/sunset times
struct SystemData: Codable {
    let country: String
    let sunrise: Int
    let sunset: Int
}

// MARK: - Geocoding Models
/// Response from OpenWeatherMap Geocoding API
struct GeocodingResponse: Codable {
    let name: String?
    let lat: Double
    let lon: Double
    let country: String?
    let state: String?
}

// MARK: - Weather Display Model
/// Simplified weather model for UI display
struct DisplayWeather: Equatable {
    let cityName: String
    let country: String
    let temperature: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let humidity: Int
    let pressure: Int
    let windSpeed: Double
    let description: String
    let iconCode: String
    let lat: Double
    let lon: Double
    
    /// Initialize from WeatherResponse
    init(from response: WeatherResponse) {
        self.cityName = response.name
        self.country = response.sys.country
        self.temperature = response.main.temp
        self.feelsLike = response.main.feelsLike
        self.tempMin = response.main.tempMin
        self.tempMax = response.main.tempMax
        self.humidity = response.main.humidity
        self.pressure = response.main.pressure
        self.windSpeed = response.wind.speed
        self.description = response.weather.first?.description ?? "No description"
        self.iconCode = response.weather.first?.icon ?? "01d"
        self.lat = response.coord.lat
        self.lon = response.coord.lon
    }
}

// MARK: - Error Handling
enum WeatherError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case decodingError(Error)
    case locationError(String)
    case notFound
    case apiKeyMissing
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL for weather API"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from weather service"
        case .decodingError(let error):
            return "Failed to parse weather data: \(error.localizedDescription)"
        case .locationError(let message):
            return "Location error: \(message)"
        case .notFound:
            return "City not found"
        case .apiKeyMissing:
            return "API key not configured"
        case .unknown:
            return "An unexpected error occurred"
        }
    }
}
