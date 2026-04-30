import XCTest
@testable import WeatherApp

// MARK: - Mock Weather API Service
class MockWeatherAPIService: WeatherAPIServiceProtocol {
    var fetchWeatherByCityShouldFail = false
    var fetchWeatherByLocationShouldFail = false
    var mockWeatherResponse: WeatherResponse?
    
    func fetchWeather(city: String) async throws -> WeatherResponse {
        if fetchWeatherByCityShouldFail {
            throw WeatherError.networkError(URLError(.networkConnectionLost))
        }
        
        return mockWeatherResponse ?? createMockWeatherResponse(city: city)
    }
    
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        if fetchWeatherByLocationShouldFail {
            throw WeatherError.networkError(URLError(.networkConnectionLost))
        }
        
        return mockWeatherResponse ?? createMockWeatherResponse(city: "Mock City")
    }
    
    func fetchWeatherIcon(_ iconCode: String) async throws -> Data {
        return Data()
    }
    
    private func createMockWeatherResponse(city: String) -> WeatherResponse {
        return WeatherResponse(
            coord: Coordinate(lon: -74.0, lat: 40.71),
            weather: [Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
            main: MainWeatherData(
                temp: 20.5,
                feelsLike: 19.0,
                tempMin: 18.0,
                tempMax: 23.0,
                pressure: 1013,
                humidity: 65
            ),
            wind: Wind(speed: 5.5, deg: 230, gust: 7.0),
            clouds: Clouds(all: 0),
            dt: 1694533200,
            sys: SystemData(country: "US", sunrise: 1694505600, sunset: 1694551200),
            timezone: -14400,
            id: 5128581,
            name: city,
            cod: 200
        )
    }
}

// MARK: - Mock Location Service
class MockLocationService: LocationServiceProtocol {
    var delegate: LocationServiceDelegate?
    var mockLocation: CLLocationCoordinate2D?
    var mockAuthorizationStatus: CLAuthorizationStatus = .notDetermined
    
    var currentLocation: CLLocationCoordinate2D? {
        return mockLocation
    }
    
    var authorizationStatus: CLAuthorizationStatus {
        return mockAuthorizationStatus
    }
    
    func requestLocationPermission() {
        mockAuthorizationStatus = .authorizedWhenInUse
        delegate?.locationServiceDidChangeAuthorization(LocationService.shared)
    }
    
    func startUpdatingLocation() {}
    func stopUpdatingLocation() {}
}

// MARK: - Mock Persistence Service
class MockPersistenceService: PersistenceServiceProtocol {
    private var lastCity: String?
    
    func saveLastSearchedCity(_ city: String) {
        lastCity = city
    }
    
    func getLastSearchedCity() -> String? {
        return lastCity
    }
    
    func clearLastSearchedCity() {
        lastCity = nil
    }
}

// MARK: - Weather View Model Tests
class WeatherViewModelTests: XCTestCase {
    var viewModel: WeatherViewModel!
    var mockAPIService: MockWeatherAPIService!
    var mockLocationService: MockLocationService!
    var mockPersistenceService: MockPersistenceService!
    
    override func setUp() {
        super.setUp()
        
        mockAPIService = MockWeatherAPIService()
        mockLocationService = MockLocationService()
        mockPersistenceService = MockPersistenceService()
        
        viewModel = WeatherViewModel(
            apiService: mockAPIService,
            locationService: mockLocationService,
            persistenceService: mockPersistenceService
        )
    }
    
    override func tearDown() {
        viewModel = nil
        mockAPIService = nil
        mockLocationService = nil
        mockPersistenceService = nil
        super.tearDown()
    }
    
    // MARK: - Test Cases
    
    func testSearchWeatherSuccess() async {
        // Arrange
        let city = "New York"
        
        // Act
        viewModel.searchWeather(city: city)
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Assert
        XCTAssertNotNil(viewModel.weather)
        XCTAssertEqual(viewModel.weather?.cityName, city)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.error)
    }
    
    func testSearchWeatherNetworkError() async {
        // Arrange
        mockAPIService.fetchWeatherByCityShouldFail = true
        let city = "Invalid"
        
        // Act
        viewModel.searchWeather(city: city)
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Assert
        XCTAssertNil(viewModel.weather)
        XCTAssertNotNil(viewModel.error)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testSearchWeatherEmptyCity() {
        // Act
        viewModel.searchWeather(city: "   ")
        
        // Assert
        XCTAssertNotNil(viewModel.error)
        XCTAssertNil(viewModel.weather)
    }
    
    func testSearchWeatherSavesLastCity() async {
        // Arrange
        let city = "Boston"
        
        // Act
        viewModel.searchWeather(city: city)
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Assert
        XCTAssertEqual(mockPersistenceService.getLastSearchedCity(), city)
    }
    
    func testLoadLastSearchedCity() async {
        // Arrange
        let lastCity = "Chicago"
        mockPersistenceService.saveLastSearchedCity(lastCity)
        
        // Act
        viewModel.loadLastSearchedCity()
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Assert
        XCTAssertNotNil(viewModel.weather)
        XCTAssertEqual(viewModel.weather?.cityName, lastCity)
    }
    
    func testRequestLocationPermission() {
        // Act
        viewModel.requestLocationPermission()
        
        // Assert
        XCTAssertTrue(viewModel.hasLocationPermission)
    }
    
    func testSearchWeatherByLocationSuccess() async {
        // Arrange
        let mockCoordinate = CLLocationCoordinate2D(latitude: 40.71, longitude: -74.0)
        mockLocationService.mockLocation = mockCoordinate
        mockLocationService.mockAuthorizationStatus = .authorizedWhenInUse
        
        // Act
        viewModel.searchWeatherByLocation()
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Assert
        XCTAssertNotNil(viewModel.weather)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testLocationNotAvailable() {
        // Arrange
        mockLocationService.mockLocation = nil
        
        // Act
        viewModel.searchWeatherByLocation()
        
        // Assert
        XCTAssertNotNil(viewModel.error)
        XCTAssertEqual(viewModel.error?.errorDescription, WeatherError.locationError("Location not available").errorDescription)
    }
}

// MARK: - Display Weather Model Tests
class DisplayWeatherTests: XCTestCase {
    
    func testDisplayWeatherInitialization() {
        // Arrange
        let weatherResponse = WeatherResponse(
            coord: Coordinate(lon: -74.0, lat: 40.71),
            weather: [Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
            main: MainWeatherData(
                temp: 20.5,
                feelsLike: 19.0,
                tempMin: 18.0,
                tempMax: 23.0,
                pressure: 1013,
                humidity: 65
            ),
            wind: Wind(speed: 5.5, deg: 230, gust: 7.0),
            clouds: Clouds(all: 0),
            dt: 1694533200,
            sys: SystemData(country: "US", sunrise: 1694505600, sunset: 1694551200),
            timezone: -14400,
            id: 5128581,
            name: "New York",
            cod: 200
        )
        
        // Act
        let displayWeather = DisplayWeather(from: weatherResponse)
        
        // Assert
        XCTAssertEqual(displayWeather.cityName, "New York")
        XCTAssertEqual(displayWeather.country, "US")
        XCTAssertEqual(displayWeather.temperature, 20.5)
        XCTAssertEqual(displayWeather.humidity, 65)
        XCTAssertEqual(displayWeather.iconCode, "01d")
    }
}

// MARK: - Error Handling Tests
class WeatherErrorTests: XCTestCase {
    
    func testErrorDescriptions() {
        XCTAssertNotNil(WeatherError.invalidURL.errorDescription)
        XCTAssertNotNil(WeatherError.notFound.errorDescription)
        XCTAssertNotNil(WeatherError.apiKeyMissing.errorDescription)
        XCTAssertNotNil(WeatherError.unknown.errorDescription)
    }
}

// Import required for tests
import CoreLocation
