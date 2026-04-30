import Foundation

// MARK: - Persistence Service Protocol
protocol PersistenceServiceProtocol {
    func saveLastSearchedCity(_ city: String)
    func getLastSearchedCity() -> String?
    func clearLastSearchedCity()
}

// MARK: - Persistence Service Implementation
class PersistenceService: PersistenceServiceProtocol {
    private let userDefaults = UserDefaults.standard
    private let lastCityKey = "last_searched_city"
    
    /// Save the last searched city to UserDefaults
    /// - Parameter city: City name to save
    func saveLastSearchedCity(_ city: String) {
        userDefaults.set(city, forKey: lastCityKey)
        userDefaults.synchronize()
    }
    
    /// Retrieve the last searched city from UserDefaults
    /// - Returns: City name if available, nil otherwise
    func getLastSearchedCity() -> String? {
        return userDefaults.string(forKey: lastCityKey)
    }
    
    /// Clear the last searched city from UserDefaults
    func clearLastSearchedCity() {
        userDefaults.removeObject(forKey: lastCityKey)
        userDefaults.synchronize()
    }
}
