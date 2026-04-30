import UIKit
import SwiftUI

// MARK: - Coordinator Protocol
protocol Coordinator: AnyObject {
    associatedtype ViewController
    
    var navigationController: UINavigationController { get set }
    
    func start() -> ViewController
}

// MARK: - AppCoordinator
class AppCoordinator: Coordinator {
    typealias ViewController = UIViewController
    
    var navigationController: UINavigationController
    
    // MARK: - Dependencies
    private let apiService: WeatherAPIServiceProtocol
    private let locationService: LocationServiceProtocol
    private let persistenceService: PersistenceServiceProtocol
    
    // MARK: - Init
    init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
        self.navigationController.navigationBar.prefersLargeTitles = true
        
        // Initialize services
        self.apiService = WeatherAPIService()
        self.locationService = LocationService.shared
        self.persistenceService = PersistenceService()
    }
    
    // MARK: - Coordinator Protocol
    
    func start() -> UIViewController {
        let viewModel = WeatherViewModel(
            apiService: apiService,
            locationService: locationService,
            persistenceService: persistenceService
        )
        
        // Create the main weather view controller
        let weatherViewController = WeatherViewController(viewModel: viewModel)
        navigationController.setViewControllers([weatherViewController], animated: false)
        
        return navigationController
    }
    
    // MARK: - Navigation Methods
    
    func showWeatherDetailView(for weather: DisplayWeather) {
        let detailViewController = WeatherDetailViewController(weather: weather, apiService: apiService)
        navigationController.pushViewController(detailViewController, animated: true)
    }
}

// MARK: - Preview Helper for SwiftUI
struct CoordinatorPreview {
    static func makePreviewCoordinator() -> AppCoordinator {
        let coordinator = AppCoordinator()
        return coordinator
    }
}
