# Weather App - iOS Application

A production-ready iOS weather application built with **MVVM-C architecture**, combining **UIKit** and **SwiftUI** frameworks. The app allows users to search for weather information by city name or use their device's location for real-time weather updates.

## 📋 Features

✅ **Search Weather by City** - Enter a US city name to fetch weather data
✅ **Location-Based Weather** - Auto-detect and display weather for current location
✅ **Auto-Load Last Search** - Remembers and loads the last searched city on app launch
✅ **Image Caching** - Efficiently caches weather icons to reduce network requests
✅ **Location Permissions** - Gracefully handles location permission requests
✅ **Responsive Design** - Supports both portrait and landscape orientations
✅ **UIKit + SwiftUI** - Hybrid approach combining both frameworks
✅ **Unit Tests** - Comprehensive test coverage for ViewModel and Model layers
✅ **Error Handling** - User-friendly error messages for all error scenarios
✅ **No Third-Party Libraries** - Built with native Swift and Apple frameworks only

## 🏗️ Architecture

### MVVM-C (Model-View-ViewModel-Coordinator)

The app follows a clean, scalable architecture pattern:

```
┌─────────────────┐
│    Views        │ (UIKit & SwiftUI)
│ (Presenters)    │
└────────┬────────┘
         │ binds to
┌────────▼────────┐
│  ViewModels     │ (Business Logic)
│ (Presenters)    │
└────────┬────────┘
         │ uses
┌────────▼────────┐
│    Models       │ (Data)
│ + Services      │
└─────────────────┘

         │
    navigated by
         │
┌────────▼────────┐
│  Coordinators   │ (Navigation)
└─────────────────┘
```

**Benefits:**
- Clear separation of concerns
- Easy to test components independently
- Reusable ViewModels
- Centralized navigation management
- SwiftUI and UIKit can share the same ViewModel

## 📁 Project Structure

```
WeatherApp/
├── App/
│   ├── AppDelegate.swift          # App lifecycle management
│   └── WeatherApp.swift           # SwiftUI entry point
│
├── Models/
│   └── WeatherModel.swift         # All data models and error types
│
├── Services/
│   ├── WeatherAPIService.swift    # API communication with caching
│   ├── LocationService.swift      # Location management
│   └── PersistenceService.swift   # UserDefaults persistence
│
├── ViewModels/
│   └── WeatherViewModel.swift     # Business logic and data binding
│
├── Views/
│   ├── UIKit/
│   │   ├── WeatherViewController.swift        # Main UIKit view
│   │   └── WeatherDetailViewController.swift  # Detail UIKit view
│   │
│   └── SwiftUI/
│       └── WeatherView.swift      # SwiftUI alternative implementation
│
├── Coordinators/
│   └── AppCoordinator.swift       # Navigation coordination
│
├── Utilities/
│   ├── Configuration.swift        # Configuration constants
│   └── Logger.swift               # Logging utility
│
├── Info.plist                     # App configuration
└── README.md
```

## 🚀 Getting Started

### Prerequisites

- Xcode 14.0 or later
- iOS 14.0 or later
- OpenWeatherMap API Key (free account at [openweathermap.org](https://openweathermap.org))

### Installation

1. **Clone the project**
   ```bash
   cd WeatherApp
   open WeatherApp.xcodeproj
   ```

2. **Get API Key**
   - Create a free account at [openweathermap.org](https://openweathermap.org)
   - Generate an API key from your account dashboard

3. **Configure API Key**
   - Open `WeatherApp/Services/WeatherAPIService.swift`
   - Replace `YOUR_API_KEY_HERE` with your actual API key:
     ```swift
     private let apiKey = "YOUR_API_KEY_HERE" // Replace with your API key
     ```

4. **Configure Location Permission**
   - The `Info.plist` already includes the required location permission keys
   - Ensure `NSLocationWhenInUseUsageDescription` is present (already configured)

5. **Run the App**
   ```bash
   Xcode → Product → Run (⌘R)
   ```

## 🔑 Key Components

### WeatherViewModel

The heart of the application. Implements MVVM pattern with Combine publishers:

```swift
class WeatherViewModel: NSObject, WeatherViewModelOutput, WeatherViewModelInput {
    @Published var weather: DisplayWeather?
    @Published var isLoading = false
    @Published var error: WeatherError?
    @Published var hasLocationPermission = false
    
    // Input actions
    func searchWeather(city: String)
    func searchWeatherByLocation()
    func requestLocationPermission()
    func loadLastSearchedCity()
}
```

**Features:**
- Reactive data binding with Combine publishers
- Async/await for network requests
- Dependency injection for testability
- Proper error handling and loading states

### WeatherAPIService

Handles all API communication:

```swift
class WeatherAPIService: WeatherAPIServiceProtocol {
    // Fetch weather by city name
    func fetchWeather(city: String) async throws -> WeatherResponse
    
    // Fetch weather by coordinates
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse
    
    // Fetch and cache weather icons
    func fetchWeatherIcon(_ iconCode: String) async throws -> Data
}
```

**Features:**
- Protocol-based design for easy mocking in tests
- Image caching using NSCache
- Error handling with custom WeatherError enum
- Proper URL encoding for city names

### LocationService

Manages device location:

```swift
class LocationService: NSObject, LocationServiceProtocol, CLLocationManagerDelegate {
    func requestLocationPermission()
    func startUpdatingLocation()
    func stopUpdatingLocation()
    var currentLocation: CLLocationCoordinate2D?
}
```

**Features:**
- Graceful permission handling
- Delegate pattern for updates
- Error handling for various location errors

### AppCoordinator

Handles navigation:

```swift
class AppCoordinator: Coordinator {
    func start() -> UIViewController
    func showWeatherDetailView(for weather: DisplayWeather)
}
```

**Features:**
- Centralized navigation management
- MVVM-C pattern implementation
- Easy to extend for additional screens

## 📱 User Interface

### UIKit Implementation

The main `WeatherViewController` provides:
- Search bar for city input
- Location button for geolocation
- Scrollable weather details display
- Loading indicator
- Error message display
- Orientation support (portrait & landscape)

### SwiftUI Implementation

`WeatherView` offers:
- Same functionality as UIKit version
- Modern SwiftUI components
- NavigationStack for navigation
- Reusable component views

Both implementations share the same ViewModel, demonstrating the power of MVVM-C architecture.

## 🧪 Testing

### Unit Tests

Comprehensive test suite included in `WeatherAppTests/`:

```swift
class WeatherViewModelTests: XCTestCase {
    // Test search weather success/failure
    func testSearchWeatherSuccess() async
    func testSearchWeatherNetworkError() async
    
    // Test location-based search
    func testSearchWeatherByLocationSuccess() async
    func testLocationNotAvailable()
    
    // Test persistence
    func testSearchWeatherSavesLastCity() async
    func testLoadLastSearchedCity() async
    
    // Test permissions
    func testRequestLocationPermission()
}
```

**Mock Services:**
- `MockWeatherAPIService` - Simulates API responses
- `MockLocationService` - Simulates location updates
- `MockPersistenceService` - Simulates data persistence

**Running Tests:**
```bash
Xcode → Product → Test (⌘U)
```

## 🔒 Error Handling

Custom `WeatherError` enum provides user-friendly error messages:

```swift
enum WeatherError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case decodingError(Error)
    case locationError(String)
    case notFound
    case apiKeyMissing
    case unknown
}
```

All errors are caught and displayed to the user through the UI.

## ♿ Accessibility

The app supports:
- VoiceOver for screen reading
- Dynamic type for text sizing
- High contrast support
- Proper button and image labeling

## 🌍 Localization Ready

The app is structured for easy localization:
- All user-facing strings can be externalized
- Error messages use localized descriptions
- Date and temperature formatting respects user locale

## ⚙️ Configuration

Key configuration values in `Utilities/Configuration.swift`:

```swift
struct APIConfiguration {
    static let apiKey = "YOUR_API_KEY_HERE"
    static let baseURL = "https://api.openweathermap.org/data/2.5"
    static let timeoutInterval: TimeInterval = 30
}

struct AppConfiguration {
    static let enableLogging = true
    static let cacheExpiration: TimeInterval = 3600 // 1 hour
}
```

## 📚 API Reference

### OpenWeatherMap API Endpoints Used

**Current Weather by City:**
```
GET /weather?q={city_name}&units=metric&appid={API_key}
```

**Current Weather by Coordinates:**
```
GET /weather?lat={latitude}&lon={longitude}&units=metric&appid={API_key}
```

**Weather Icons:**
```
GET https://openweathermap.org/img/wn/{icon_code}@2x.png
```

## 🐛 Logging

Debug logging is available in DEBUG builds:

```swift
Logger.debug("Debug message")
Logger.info("Info message")
Logger.warning("Warning message")
Logger.error("Error message")
```

Enable/disable in `Configuration.swift`:
```swift
static let enableLogging = true
```

## 🎯 Code Quality

**Best Practices Implemented:**
- ✅ Proper separation of concerns
- ✅ Dependency injection for testability
- ✅ Comprehensive error handling
- ✅ Async/await for concurrency
- ✅ Protocol-based design
- ✅ SOLID principles adherence
- ✅ Memory leak prevention with weak references
- ✅ Type-safe code with Swift's type system

## 📝 Comments and Documentation

The code includes:
- MARK sections for clear organization
- Detailed function documentation
- Comments explaining complex logic
- TODO comments for future improvements

Example:
```swift
/// Fetch weather by city name
/// - Parameter city: City name to search for
/// - Returns: WeatherResponse with weather data
/// - Throws: WeatherError if request fails
func fetchWeather(city: String) async throws -> WeatherResponse
```

## 🚀 Performance Optimizations

1. **Image Caching** - Weather icons cached with NSCache
2. **Lazy Loading** - UI elements rendered only when needed
3. **Async/Await** - Non-blocking API calls
4. **Efficient Data Structures** - Minimal object allocations
5. **URL Encoding** - Proper handling of special characters in city names

## 🔄 Data Flow

```
User Input (Search/Location)
        ↓
   ViewModel.searchWeather()
        ↓
  WeatherAPIService
        ↓
  Decode JSON Response
        ↓
  Display Model (DisplayWeather)
        ↓
   Update Publishers
        ↓
  UIKit/SwiftUI Views Update
        ↓
   Display Weather Information
```

## 📋 Checklist - Requirements Met

- [x] Browser/Native app-based application
- [x] Search Screen with city input
- [x] Display weather information
- [x] Download and display weather icons
- [x] Image caching
- [x] Auto-load last city on launch
- [x] Location permission request
- [x] Retrieve weather by default if permission granted
- [x] MVVM-C Architecture
- [x] UIKit and SwiftUI
- [x] Dependency Injection
- [x] Orientation and Size Classes support
- [x] No third-party libraries
- [x] Unit tests
- [x] Error handling with user-friendly messages
- [x] Well-commented code
- [x] Proper separation of concerns
- [x] Defensive code for edge cases

## 🤝 Contributing

When adding new features:
1. Follow the MVVM-C pattern
2. Add unit tests for new ViewModels
3. Use dependency injection
4. Add comprehensive comments
5. Handle all error cases

## 📄 License

This project is part of a coding challenge and is provided as-is.

## 👤 Author

Built as a demonstration of iOS best practices and architecture patterns.

---

**Last Updated:** February 2026
**Swift Version:** 5.9+
**iOS Minimum Deployment:** 14.0+
**Xcode Version:** 14.0+
