import UIKit
import Combine

// MARK: - Weather View Controller (UIKit)
class WeatherViewController: UIViewController {
    
    // MARK: - Properties
    private let viewModel: WeatherViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let containerView = UIView()
    
    private let searchBar = UISearchBar()
    private let searchButton = UIButton(type: .system)
    private let locationButton = UIButton(type: .system)
    
    private let weatherIconImageView = UIImageView()
    private let temperatureLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let locationLabel = UILabel()
    
    private let detailsStackView = UIStackView()
    private let feelsLikeLabel = UILabel()
    private let humidityLabel = UILabel()
    private let pressureLabel = UILabel()
    private let windSpeedLabel = UILabel()
    private let minMaxTempLabel = UILabel()
    
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    
    // MARK: - Init
    init(viewModel: WeatherViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupConstraints()
        bindViewModel()
        
        // Load last searched city on app launch
        viewModel.loadLastSearchedCity()
        
        // Request location permission if needed
        if viewModel.hasLocationPermission {
            viewModel.requestLocationPermission()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.prefersLargeTitles = true
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        // Handle size class changes for orientation support
        updateLayoutForSizeClass()
    }
    
    // MARK: - Setup Methods
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Weather"
        
        // Configure search bar
        searchBar.placeholder = "Enter city name (USA)"
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        view.addSubview(searchBar)
        
        // Configure location button
        locationButton.setTitle("📍 Use My Location", for: .normal)
        locationButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        locationButton.addTarget(self, action: #selector(didTapLocationButton), for: .touchUpInside)
        view.addSubview(locationButton)
        
        // Configure scroll view
        scrollView.showsVerticalScrollIndicator = true
        view.addSubview(scrollView)
        scrollView.addSubview(containerView)
        
        // Configure weather icon
        weatherIconImageView.contentMode = .scaleAspectFit
        weatherIconImageView.tintColor = .systemBlue
        containerView.addSubview(weatherIconImageView)
        
        // Configure temperature label
        temperatureLabel.font = .systemFont(ofSize: 48, weight: .bold)
        temperatureLabel.textAlignment = .center
        containerView.addSubview(temperatureLabel)
        
        // Configure description label
        descriptionLabel.font = .systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textAlignment = .center
        descriptionLabel.textColor = .secondaryLabel
        containerView.addSubview(descriptionLabel)
        
        // Configure location label
        locationLabel.font = .systemFont(ofSize: 14, weight: .medium)
        locationLabel.textAlignment = .center
        locationLabel.textColor = .tertiaryLabel
        containerView.addSubview(locationLabel)
        
        // Configure details stack view
        detailsStackView.axis = .vertical
        detailsStackView.spacing = 8
        detailsStackView.distribution = .fillEqually
        containerView.addSubview(detailsStackView)
        
        // Add detail labels to stack
        setupDetailLabels()
        
        // Configure loading indicator
        loadingIndicator.hidesWhenStopped = true
        containerView.addSubview(loadingIndicator)
        
        // Configure error label
        errorLabel.font = .systemFont(ofSize: 14, weight: .medium)
        errorLabel.textColor = .systemRed
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        containerView.addSubview(errorLabel)
        
        // Initial state
        hideWeatherDetails()
    }
    
    private func setupDetailLabels() {
        let details = [feelsLikeLabel, humidityLabel, pressureLabel, windSpeedLabel, minMaxTempLabel]
        for label in details {
            label.font = .systemFont(ofSize: 14, weight: .regular)
            label.numberOfLines = 2
            label.textAlignment = .center
            label.textColor = .label
            detailsStackView.addArrangedSubview(label)
        }
    }
    
    private func setupConstraints() {
        // Search bar constraints
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchBar.heightAnchor.constraint(equalToConstant: 56)
        ])
        
        // Location button constraints
        locationButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            locationButton.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            locationButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            locationButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        // Scroll view constraints
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: locationButton.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // Container view constraints
        containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            containerView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])
        
        // Weather icon constraints
        weatherIconImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            weatherIconImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            weatherIconImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            weatherIconImageView.widthAnchor.constraint(equalToConstant: 100),
            weatherIconImageView.heightAnchor.constraint(equalToConstant: 100)
        ])
        
        // Temperature label constraints
        temperatureLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            temperatureLabel.topAnchor.constraint(equalTo: weatherIconImageView.bottomAnchor, constant: 16),
            temperatureLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            temperatureLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])
        
        // Description label constraints
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            descriptionLabel.topAnchor.constraint(equalTo: temperatureLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])
        
        // Location label constraints
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            locationLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 4),
            locationLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            locationLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])
        
        // Details stack view constraints
        detailsStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            detailsStackView.topAnchor.constraint(equalTo: locationLabel.bottomAnchor, constant: 24),
            detailsStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            detailsStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            detailsStackView.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -16)
        ])
        
        // Loading indicator constraints
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
        
        // Error label constraints
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            errorLabel.topAnchor.constraint(equalTo: locationLabel.bottomAnchor, constant: 24),
            errorLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            errorLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])
    }
    
    private func bindViewModel() {
        // Bind weather data
        viewModel.weatherPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] weather in
                self?.updateWeatherUI(weather)
            }
            .store(in: &cancellables)
        
        // Bind loading state
        viewModel.isLoadingPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.updateLoadingState(isLoading)
            }
            .store(in: &cancellables)
        
        // Bind error state
        viewModel.errorPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                self?.updateErrorState(error)
            }
            .store(in: &cancellables)
        
        // Bind location permission state
        viewModel.hasLocationPermissionPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hasPermission in
                self?.updateLocationButtonState(hasPermission)
            }
            .store(in: &cancellables)
    }
    
    private func updateWeatherUI(_ weather: DisplayWeather?) {
        guard let weather = weather else {
            hideWeatherDetails()
            return
        }
        
        // Update labels
        temperatureLabel.text = String(format: "%.0f°C", weather.temperature)
        descriptionLabel.text = weather.description.capitalized
        locationLabel.text = "\(weather.cityName), \(weather.country)"
        
        feelsLikeLabel.text = String(format: "Feels like: %.0f°C", weather.feelsLike)
        humidityLabel.text = String(format: "Humidity: %d%%", weather.humidity)
        pressureLabel.text = String(format: "Pressure: %d hPa", weather.pressure)
        windSpeedLabel.text = String(format: "Wind: %.1f m/s", weather.windSpeed)
        minMaxTempLabel.text = String(format: "Min: %.0f°C / Max: %.0f°C", weather.tempMin, weather.tempMax)
        
        // Load and display weather icon
        loadWeatherIcon(weather.iconCode)
        
        // Show details, hide error
        showWeatherDetails()
        errorLabel.text = nil
    }
    
    private func loadWeatherIcon(_ iconCode: String) {
        // Create placeholder image while loading
        let placeholderConfig = UIImage.SymbolConfiguration(pointSize: 50)
        weatherIconImageView.image = UIImage(systemName: "cloud.sun", withConfiguration: placeholderConfig)
        
        // Fetch icon from API
        Task {
            do {
                let imageData = try await viewModel.apiService.fetchWeatherIcon(iconCode)
                await MainActor.run {
                    self.weatherIconImageView.image = UIImage(data: imageData)
                }
            } catch {
                // Keep placeholder if fetch fails
                print("Failed to load weather icon: \(error)")
            }
        }
    }
    
    private func updateLoadingState(_ isLoading: Bool) {
        if isLoading {
            loadingIndicator.startAnimating()
            hideWeatherDetails()
        } else {
            loadingIndicator.stopAnimating()
        }
    }
    
    private func updateErrorState(_ error: WeatherError?) {
        guard let error = error else {
            errorLabel.text = nil
            return
        }
        
        errorLabel.text = error.errorDescription
        hideWeatherDetails()
    }
    
    private func updateLocationButtonState(_ hasPermission: Bool) {
        let title = hasPermission ? "📍 Use My Location" : "📍 Enable Location"
        locationButton.setTitle(title, for: .normal)
        locationButton.isEnabled = true
    }
    
    private func showWeatherDetails() {
        weatherIconImageView.alpha = 1
        temperatureLabel.alpha = 1
        descriptionLabel.alpha = 1
        locationLabel.alpha = 1
        detailsStackView.alpha = 1
    }
    
    private func hideWeatherDetails() {
        weatherIconImageView.alpha = 0.3
        temperatureLabel.alpha = 0
        descriptionLabel.alpha = 0
        locationLabel.alpha = 0
        detailsStackView.alpha = 0
    }
    
    private func updateLayoutForSizeClass() {
        if traitCollection.horizontalSizeClass == .regular {
            // Landscape/Regular size - adjust layout
            temperatureLabel.font = .systemFont(ofSize: 56, weight: .bold)
        } else {
            // Portrait/Compact size
            temperatureLabel.font = .systemFont(ofSize: 48, weight: .bold)
        }
    }
    
    // MARK: - Actions
    
    @objc private func didTapLocationButton() {
        viewModel.requestLocationPermission()
    }
}

// MARK: - UISearchBarDelegate
extension WeatherViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let city = searchBar.text, !city.isEmpty else { return }
        
        searchBar.resignFirstResponder()
        viewModel.searchWeather(city: city)
    }
}

// MARK: - API Service Access Helper
extension WeatherViewController {
    var apiService: WeatherAPIServiceProtocol {
        return WeatherAPIService()
    }
}
