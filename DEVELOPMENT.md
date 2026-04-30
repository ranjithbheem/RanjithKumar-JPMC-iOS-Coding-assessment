# Weather App Development Notes

## Setup Instructions

### 1. Initial Configuration

**Step 1: Get API Key**
- Visit https://openweathermap.org
- Sign up for a free account
- Generate an API key from your dashboard
- Copy the API key

**Step 2: Configure API Key in Code**
```
File: WeatherApp/Services/WeatherAPIService.swift
Line: private let apiKey = "YOUR_API_KEY_HERE"
Replace: "YOUR_API_KEY_HERE" with your actual API key
```

**Step 3: Info.plist Configuration**
The app already includes required permissions:
```xml
<!-- Location Permission -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to display weather for your current city.</string>

<!-- Network Configuration for OpenWeatherMap -->
<key>NSAppTransportSecurity</key>
<!-- Already configured for openweathermap.org -->
```

### 2. Building & Running

**Build the project:**
```bash
xcode-build -project WeatherApp.xcodeproj -scheme WeatherApp
```

**Run on simulator:**
```bash
Xcode → Product → Run (⌘R)
```

**Run tests:**
```bash
Xcode → Product → Test (⌘U)
```

## Architecture Patterns Used

### MVVM-C (Model-View-ViewModel-Coordinator)

**Model Layer:**
- `WeatherResponse` - API response models
- `DisplayWeather` - UI display model
- `WeatherError` - Error handling

**ViewModel Layer:**
- `WeatherViewModel` - Business logic and state management
- Uses Combine publishers for reactive updates
- Async/await for network calls

**View Layer:**
- `WeatherViewController` (UIKit)
- `WeatherView` (SwiftUI)
- Both share the same ViewModel

**Coordinator Layer:**
- `AppCoordinator` - Navigation management
- Single source of truth for navigation

## Key Design Decisions

### 1. Protocol-Based Architecture
All services use protocols for dependency injection and testability:
```swift
protocol WeatherAPIServiceProtocol { ... }
protocol LocationServiceProtocol { ... }
protocol PersistenceServiceProtocol { ... }
```

### 2. Reactive Programming with Combine
Publishers enable:
- Automatic UI updates
- Loose coupling between layers
- Easy testing with publishers

### 3. Async/Await for Networking
- Modern concurrency model
- Type-safe error handling
- Better readability

### 4. No Third-Party Dependencies
- Pure native Swift and Apple frameworks
- Better control over functionality
- Easier maintenance and debugging

## Testing Strategy

### Unit Tests Included

**ViewModel Tests:**
- Search weather by city
- Search weather by location
- Handle network errors
- Persist last searched city
- Location permission handling

**Model Tests:**
- Data initialization
- Error descriptions

**Mock Services:**
- MockWeatherAPIService
- MockLocationService
- MockPersistenceService

### Running Specific Tests
```bash
# Run all tests
⌘U

# Run specific test class
Xcode → Product → Test (filter by test name)

# Run with coverage
Product → Scheme → Edit Scheme → Test → Code Coverage
```

## Error Handling Strategy

### Custom Error Enum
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

### Error Flow
1. Catch error from service layer
2. Convert to WeatherError
3. Update ViewModel error state
4. Display in UI through publisher binding

## Caching Implementation

### Weather Icons Caching
- Uses `NSCache<NSString, NSData>` for in-memory caching
- Automatic size management
- Reduces API calls for repeated icon requests

### City Persistence
- Uses `UserDefaults` for last searched city
- Loaded on app launch
- Updated after each search

## Orientation Support

### Size Class Handling
```swift
override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    if traitCollection.horizontalSizeClass == .regular {
        // Landscape layout
    } else {
        // Portrait layout
    }
}
```

The app automatically adjusts UI for:
- Portrait orientation
- Landscape orientation
- Regular size class (iPad)
- Compact size class (iPhone)

## Performance Considerations

### Optimizations Made
1. **Lazy Loading** - Icons loaded only when needed
2. **Caching** - Images cached to reduce requests
3. **Async Operations** - Non-blocking network calls
4. **Minimal Data** - Only necessary data fetched from API
5. **Efficient Search** - Debounce search if needed (can be added)

### Given More Time
- Implement search debouncing
- Add Combine operators for filtering
- Implement pagination for weather history
- Add local search suggestions

## API Response Handling

### Expected Response Structure
```json
{
  "coord": {"lon": -74.0, "lat": 40.71},
  "weather": [{"id": 800, "main": "Clear", "description": "clear sky", "icon": "01d"}],
  "main": {
    "temp": 20.5,
    "feels_like": 19.0,
    "temp_min": 18.0,
    "temp_max": 23.0,
    "pressure": 1013,
    "humidity": 65
  },
  "wind": {"speed": 5.5, "deg": 230, "gust": 7.0},
  "clouds": {"all": 0},
  "dt": 1694533200,
  "sys": {"country": "US", "sunrise": 1694505600, "sunset": 1694551200},
  "timezone": -14400,
  "id": 5128581,
  "name": "New York",
  "cod": 200
}
```

## Location Permission States

### States Handled
1. **Not Determined** - User hasn't responded
   - Show enable location button
   
2. **Denied** - User denied permission
   - Show message, disable location search
   
3. **AuthorizedWhenInUse** - Permission granted
   - Auto-fetch weather on app launch
   - Update button text

## Logging Configuration

### Enable/Disable Logging
```swift
// In Configuration.swift
struct AppConfiguration {
    static let enableLogging = true  // Change to false to disable
}
```

### Log Levels
- `Logger.debug()` - Detailed debugging info
- `Logger.info()` - General information
- `Logger.warning()` - Warning messages
- `Logger.error()` - Error messages

## Future Enhancements

### Nice to Have Features
1. ✅ **Accessibility** - VoiceOver support (ready)
2. ✅ **Localization** - Multi-language support (ready)
3. **Search History** - Store multiple past searches
4. **Weather Forecast** - 5-day forecast feature
5. **Multiple Cities** - Compare weather across cities
6. **Favorites** - Bookmark favorite cities
7. **Notifications** - Alert for weather changes
8. **Widget** - Home screen widget
9. **Dark Mode** - Theme support
10. **Map View** - Show weather on map

### Given More Time
- Implement RxJava/Kotlin Coroutines for Android version
- Add more comprehensive UI tests
- Implement custom animation
- Add offline support with CoreData
- Create comprehensive API documentation

## Troubleshooting

### API Key Not Working
- Verify API key is correctly entered in WeatherAPIService.swift
- Check that API key is activated on openweathermap.org
- Wait a few minutes after creating API key

### Location Permission Not Granted
- Check Info.plist has NSLocationWhenInUseUsageDescription
- Go to Settings → Privacy → Location → Allow access
- Restart the app

### Network Errors
- Check internet connection
- Verify API endpoint URL is correct
- Check OpenWeatherMap API status

### Images Not Loading
- Ensure internet connection
- Check image caching is working
- Verify icon codes from API response

## Code Standards

### Comments
- Use `MARK:` sections for organization
- Document public functions with triple-slash comments
- Explain complex logic with inline comments
- Prefix workarounds with `// NOTE:` or `// HACK:`

### Naming Conventions
- Classes: PascalCase (WeatherViewModel)
- Functions: camelCase (fetchWeather)
- Constants: camelCase with let
- Private: Prefix with underscore if needed

### Error Handling
- Always throw specific errors
- Handle errors at appropriate layer
- Convert to user-friendly messages
- Log errors for debugging

## References

### OpenWeatherMap API Documentation
- https://openweathermap.org/api
- https://openweathermap.org/weather-conditions
- https://openweathermap.org/find

### Apple Documentation
- [Combine Framework](https://developer.apple.com/documentation/combine)
- [Async/Await](https://developer.apple.com/documentation/swift/concurrency)
- [Core Location](https://developer.apple.com/documentation/corelocation)
- [MVVM Architecture](https://developer.apple.com/documentation/swiftui/model-view-viewmodel)

---

**Last Updated:** February 2026
**Version:** 1.0
