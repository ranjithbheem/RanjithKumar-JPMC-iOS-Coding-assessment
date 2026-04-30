// MARK: - Configuration Constants
struct APIConfiguration {
    /// OpenWeatherMap API Key
    /// TODO: Replace with your actual API key from openweathermap.org
    static let apiKey = "YOUR_API_KEY_HERE"
    
    /// Base URL for OpenWeatherMap API
    static let baseURL = "https://api.openweathermap.org/data/2.5"
    
    /// Weather icon base URL
    static let iconBaseURL = "https://openweathermap.org/img/wn"
    
    /// API Request timeout interval (in seconds)
    static let timeoutInterval: TimeInterval = 30
}

// MARK: - App Configuration
struct AppConfiguration {
    /// Whether to show debug logging
    static let enableLogging = true
    
    /// Whether to mock API responses (for testing)
    static let useMockAPI = false
    
    /// Cache expiration time (in seconds)
    static let cacheExpiration: TimeInterval = 3600 // 1 hour
}

// MARK: - UI Configuration
struct UIConfiguration {
    /// Standard corner radius for UI elements
    static let cornerRadius: CGFloat = 8.0
    
    /// Standard padding/spacing values
    static let standardPadding: CGFloat = 16.0
    static let smallPadding: CGFloat = 8.0
    static let largePadding: CGFloat = 24.0
}
