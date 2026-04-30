import SwiftUI

// MARK: - SwiftUI App Entry Point
@main
struct WeatherApp: App {
    var body: some Scene {
        WindowGroup {
            WeatherViewControllerRepresentable()
                .ignoresSafeArea()
        }
    }
}

// MARK: - UIKit to SwiftUI Bridge
struct WeatherViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        let coordinator = AppCoordinator()
        return coordinator.start()
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // No update needed
    }
}
