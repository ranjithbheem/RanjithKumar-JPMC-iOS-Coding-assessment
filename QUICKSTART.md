# QuickStart Guide - Weather App

## 🚀 5-Minute Setup

### Step 1: Get Your API Key (2 minutes)
1. Go to https://openweathermap.org
2. Click "Sign Up" → Create free account
3. Go to API keys section
4. Copy your default API key

### Step 2: Configure App (1 minute)
1. Open `WeatherApp/Services/WeatherAPIService.swift`
2. Find line: `private let apiKey = "YOUR_API_KEY_HERE"`
3. Replace with: `private let apiKey = "paste_your_api_key_here"`
4. Save file

### Step 3: Run App (2 minutes)
```bash
# Open in Xcode
open WeatherApp.xcodeproj

# Product → Run (⌘R)
# Or click Play button
```

## ✅ Features Checklist

### Implemented ✓
- [x] Search by city name
- [x] Display temperature, humidity, wind, pressure
- [x] Show weather icon
- [x] Icon caching
- [x] Last city auto-load
- [x] Location permission request
- [x] Auto-load by location
- [x] MVVM-C architecture
- [x] UIKit implementation
- [x] SwiftUI implementation
- [x] Unit tests
- [x] Error handling
- [x] Orientation support
- [x] No third-party libraries
- [x] Well-commented code
- [x] Separation of concerns

### Testing
```bash
# Run all tests
⌘U

# Or: Product → Test
```

## 📁 Key Files

| File | What to Modify |
|------|----------------|
| WeatherAPIService.swift | ADD YOUR API KEY HERE |
| WeatherViewModel.swift | Business logic |
| WeatherViewController.swift | UIKit UI |
| WeatherView.swift | SwiftUI UI |

## 🎯 Main Components

```
WeatherViewModel          <- Controls everything
├── Search: searchWeather("New York")
├── Location: requestLocationPermission()
└── Last City: loadLastSearchedCity()

WeatherAPIService         <- Talks to API
├── Fetch by city
├── Fetch by location
└── Cache icons

LocationService           <- Device location
├── Ask for permission
└── Get coordinates

PersistenceService        <- Save data
└── Remember last city
```

## 🔧 Configuration

```swift
// Add your API key here:
File: WeatherApp/Services/WeatherAPIService.swift
Line 11: private let apiKey = "YOUR_API_KEY_HERE"
```

## 📱 App Screens

### Search Screen
- Enter city name
- Button: "Use My Location"
- Display: Temperature + Weather Icon
- Details: Humidity, Wind, Pressure, etc.

### Detail Screen (tap for more info)
- City name + Country
- Large weather icon
- Detailed weather cards

## ⚠️ Common Issues

### API Key Not Working
- ✓ Check key is correct
- ✓ Give it a few minutes to activate
- ✓ Check you're on free tier

### Location Not Working
- ✓ Enable location permission in app
- ✓ Settings → Privacy → Location → Allow

### No Internet
- ✓ Check WiFi/cellular
- ✓ Try refreshing app

## 📚 Important Files

```
Documentation:
├── README.md                 ← Full documentation
├── DEVELOPMENT.md           ← Setup & troubleshooting
└── PROJECT_STRUCTURE.md     ← File organization

Code:
├── WeatherViewModel.swift    ← Main logic
├── WeatherAPIService.swift   ← API calls (ADD KEY HERE)
├── WeatherViewController.swift ← Main screen
└── WeatherView.swift         ← SwiftUI alternative

Tests:
└── WeatherViewModelTests.swift ← Run with ⌘U
```

## 🧪 Run Tests

```bash
Xcode → Product → Test (⌘U)
```

All tests use mock services, no API key needed for tests.

## 🎓 Architecture at a Glance

```
View (UIKit/SwiftUI)
    ↓ binds to
ViewModel (WeatherViewModel)
    ↓ uses
Services (API, Location, Persistence)
    ↓
Models (Weather data)

Coordinator manages navigation
```

## 💡 Next Steps

1. ✅ Add API key
2. ✅ Run app
3. ✅ Search for a city
4. ✅ Try location feature
5. ✅ Run tests

## 📞 Need Help?

See **DEVELOPMENT.md** for:
- Detailed setup instructions
- Troubleshooting guide
- Architecture explanation
- Code quality standards

See **README.md** for:
- Complete documentation
- Feature list
- API reference
- Performance info

---

**Quick Summary:**
- No external dependencies ✓
- Both UIKit + SwiftUI ✓
- Full MVVM-C architecture ✓
- Unit tests included ✓
- Production-ready code ✓
