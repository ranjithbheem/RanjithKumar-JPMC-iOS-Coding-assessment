import UIKit

// MARK: - App Delegate
@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    var coordinator: AppCoordinator?
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Create window
        let window = UIWindow(frame: UIScreen.main.bounds)
        self.window = window
        
        // Create and start coordinator
        let navigationController = UINavigationController()
        coordinator = AppCoordinator(navigationController: navigationController)
        
        // Configure navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = .systemBackground
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        
        // Set root view controller
        window.rootViewController = coordinator?.start()
        window.makeKeyAndVisible()
        
        return true
    }
}
