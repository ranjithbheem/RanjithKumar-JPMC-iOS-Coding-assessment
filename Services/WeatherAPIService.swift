import Foundation

// MARK: - Weather API Service Protocol
protocol WeatherAPIServiceProtocol {
    func fetchWeather(city: String) async throws -> WeatherResponse
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse
    func fetchWeatherIcon(_ iconCode: String) async throws -> Data
}

// MARK: - Weather API Service Implementation
class WeatherAPIService: WeatherAPIServiceProtocol {
    private let apiKey = "YOUR_API_KEY_HERE" // TODO: Replace with actual API key
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    private let session: URLSession
    private let imageCache = NSCache<NSString, NSData>()
    
    init(session: URLSession = URLSession.shared) {
        self.session = session
    }
    
    /// Fetch weather by city name
    /// - Parameter city: City name to search for
    /// - Returns: WeatherResponse with weather data
    func fetchWeather(city: String) async throws -> WeatherResponse {
        guard !apiKey.contains("YOUR_API_KEY") else {
            throw WeatherError.apiKeyMissing
        }
        
        // Encode city name for URL
        guard let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw WeatherError.invalidURL
        }
        
        let urlString = "\(baseURL)/weather?q=\(encodedCity)&units=metric&appid=\(apiKey)"
        return try await performRequest(urlString: urlString)
    }
    
    /// Fetch weather by coordinates
    /// - Parameters:
    ///   - latitude: Location latitude
    ///   - longitude: Location longitude
    /// - Returns: WeatherResponse with weather data
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        guard !apiKey.contains("YOUR_API_KEY") else {
            throw WeatherError.apiKeyMissing
        }
        
        let urlString = "\(baseURL)/weather?lat=\(latitude)&lon=\(longitude)&units=metric&appid=\(apiKey)"
        return try await performRequest(urlString: urlString)
    }
    
    /// Fetch weather icon from OpenWeatherMap
    /// - Parameter iconCode: Icon code from weather response
    /// - Returns: Image data
    func fetchWeatherIcon(_ iconCode: String) async throws -> Data {
        // Check cache first
        let cacheKey = NSString(string: iconCode)
        if let cachedData = imageCache.object(forKey: cacheKey) {
            return Data(cachedData)
        }
        
        let iconURLString = "https://openweathermap.org/img/wn/\(iconCode)@2x.png"
        guard let url = URL(string: iconURLString) else {
            throw WeatherError.invalidURL
        }
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw WeatherError.invalidResponse
        }
        
        // Cache the image data
        imageCache.setObject(data as NSData, forKey: cacheKey)
        
        return data
    }
    
    // MARK: - Private Methods
    
    /// Perform API request
    /// - Parameter urlString: URL string for the request
    /// - Returns: WeatherResponse decoded from JSON
    private func performRequest(urlString: String) async throws -> WeatherResponse {
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            // Validate HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 200...299:
                break
            case 404:
                throw WeatherError.notFound
            default:
                throw WeatherError.invalidResponse
            }
            
            // Decode JSON response
            let decoder = JSONDecoder()
            let weatherResponse = try decoder.decode(WeatherResponse.self, from: data)
            return weatherResponse
        } catch let error as WeatherError {
            throw error
        } catch let decodingError as DecodingError {
            throw WeatherError.decodingError(decodingError)
        } catch {
            throw WeatherError.networkError(error)
        }
    }
}
