import Foundation
import Combine

// MARK: - WeatherViewModel Output Protocol
protocol WeatherViewModelOutput {
    var weatherPublisher: AnyPublisher<DisplayWeather?, Never> { get }
    var isLoadingPublisher: AnyPublisher<Bool, Never> { get }
    var errorPublisher: AnyPublisher<WeatherError?, Never> { get }
    var hasLocationPermissionPublisher: AnyPublisher<Bool, Never> { get }
}

// MARK: - WeatherViewModel Input/Action Protocol
protocol WeatherViewModelInput {
    func searchWeather(city: String)
    func searchWeatherByLocation()
    func requestLocationPermission()
    func loadLastSearchedCity()
}

// MARK: - WeatherViewModel
class WeatherViewModel: NSObject, WeatherViewModelOutput, WeatherViewModelInput, LocationServiceDelegate {
    
    // MARK: - Published Properties (Outputs)
    @Published var weather: DisplayWeather?
    @Published var isLoading = false
    @Published var error: WeatherError?
    @Published var hasLocationPermission = false
    
    // MARK: - Publishers
    var weatherPublisher: AnyPublisher<DisplayWeather?, Never> {
        $weather.eraseToAnyPublisher()
    }
    
    var isLoadingPublisher: AnyPublisher<Bool, Never> {
        $isLoading.eraseToAnyPublisher()
    }
    
    var errorPublisher: AnyPublisher<WeatherError?, Never> {
        $error.eraseToAnyPublisher()
    }
    
    var hasLocationPermissionPublisher: AnyPublisher<Bool, Never> {
        $hasLocationPermission.eraseToAnyPublisher()
    }
    
    // MARK: - Dependencies
    private let apiService: WeatherAPIServiceProtocol
    private let locationService: LocationServiceProtocol
    private let persistenceService: PersistenceServiceProtocol
    
    // MARK: - Init
    init(apiService: WeatherAPIServiceProtocol,
         locationService: LocationServiceProtocol,
         persistenceService: PersistenceServiceProtocol) {
        self.apiService = apiService
        self.locationService = locationService
        self.persistenceService = persistenceService
        super.init()
        
        // Set location service delegate
        if let locService = locationService as? LocationService {
            locService.delegate = self
        }
        
        // Check initial authorization status
        updateLocationPermissionStatus()
    }
    
    // MARK: - Input Methods
    
    /// Search weather for a specific city
    /// - Parameter city: City name to search
    func searchWeather(city: String) {
        guard !city.trimmingCharacters(in: .whitespaces).isEmpty else {
            error = WeatherError.locationError("Please enter a city name")
            return
        }
        
        isLoading = true
        error = nil
        
        Task {
            do {
                let response = try await apiService.fetchWeather(city: city)
                let displayWeather = DisplayWeather(from: response)
                
                await MainActor.run {
                    self.weather = displayWeather
                    self.isLoading = false
                    self.persistenceService.saveLastSearchedCity(city)
                }
            } catch let weatherError as WeatherError {
                await MainActor.run {
                    self.error = weatherError
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = WeatherError.unknown
                    self.isLoading = false
                }
            }
        }
    }
    
    /// Search weather using device location
    func searchWeatherByLocation() {
        guard let location = locationService.currentLocation else {
            error = WeatherError.locationError("Location not available")
            return
        }
        
        isLoading = true
        error = nil
        
        Task {
            do {
                let response = try await apiService.fetchWeather(
                    latitude: location.latitude,
                    longitude: location.longitude
                )
                let displayWeather = DisplayWeather(from: response)
                
                await MainActor.run {
                    self.weather = displayWeather
                    self.isLoading = false
                    self.persistenceService.saveLastSearchedCity(displayWeather.cityName)
                }
            } catch let weatherError as WeatherError {
                await MainActor.run {
                    self.error = weatherError
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = WeatherError.unknown
                    self.isLoading = false
                }
            }
        }
    }
    
    /// Request location permission from user
    func requestLocationPermission() {
        locationService.requestLocationPermission()
        locationService.startUpdatingLocation()
    }
    
    /// Load and display the last searched city
    func loadLastSearchedCity() {
        guard let lastCity = persistenceService.getLastSearchedCity() else {
            return
        }
        
        searchWeather(city: lastCity)
    }
    
    // MARK: - Private Methods
    
    private func updateLocationPermissionStatus() {
        if let locService = locationService as? LocationService {
            hasLocationPermission = locService.authorizationStatus == .authorizedWhenInUse
        }
    }
    
    // MARK: - LocationServiceDelegate
    
    func locationService(_ service: LocationService, didUpdateLocation location: CLLocationCoordinate2D) {
        // Location updated, ready to fetch weather by location
        searchWeatherByLocation()
    }
    
    func locationService(_ service: LocationService, didFailWithError error: Error) {
        self.error = error as? WeatherError ?? WeatherError.unknown
    }
    
    func locationServiceDidChangeAuthorization(_ service: LocationService) {
        updateLocationPermissionStatus()
    }
}

// Need to import CoreLocation for CLLocationCoordinate2D
import CoreLocation
