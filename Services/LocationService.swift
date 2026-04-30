import Foundation
import CoreLocation

// MARK: - Location Service Protocol
protocol LocationServiceProtocol {
    var delegate: LocationServiceDelegate? { get set }
    func requestLocationPermission()
    func startUpdatingLocation()
    func stopUpdatingLocation()
    var currentLocation: CLLocationCoordinate2D? { get }
    var authorizationStatus: CLAuthorizationStatus { get }
}

// MARK: - Location Service Delegate
protocol LocationServiceDelegate: AnyObject {
    func locationService(_ service: LocationService, didUpdateLocation location: CLLocationCoordinate2D)
    func locationService(_ service: LocationService, didFailWithError error: Error)
    func locationServiceDidChangeAuthorization(_ service: LocationService)
}

// MARK: - Location Service Implementation
class LocationService: NSObject, LocationServiceProtocol, CLLocationManagerDelegate {
    static let shared = LocationService()
    
    private let locationManager = CLLocationManager()
    weak var delegate: LocationServiceDelegate?
    
    private(set) var currentLocation: CLLocationCoordinate2D?
    var authorizationStatus: CLAuthorizationStatus {
        locationManager.authorizationStatus
    }
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    
    /// Request user permission to access location
    func requestLocationPermission() {
        // Request "when in use" permission
        // NOTE: Must add NSLocationWhenInUseUsageDescription to Info.plist
        locationManager.requestWhenInUseAuthorization()
    }
    
    /// Start updating location
    func startUpdatingLocation() {
        locationManager.startUpdatingLocation()
    }
    
    /// Stop updating location
    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }
    
    // MARK: - CLLocationManagerDelegate
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        currentLocation = location.coordinate
        delegate?.locationService(self, didUpdateLocation: location.coordinate)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Handle location errors gracefully
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                let error = WeatherError.locationError("Location permission denied")
                delegate?.locationService(self, didFailWithError: error)
            case .network:
                let error = WeatherError.locationError("Network error retrieving location")
                delegate?.locationService(self, didFailWithError: error)
            default:
                delegate?.locationService(self, didFailWithError: error)
            }
        } else {
            delegate?.locationService(self, didFailWithError: error)
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        delegate?.locationServiceDidChangeAuthorization(self)
    }
}
