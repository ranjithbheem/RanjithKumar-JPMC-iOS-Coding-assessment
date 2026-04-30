import UIKit

// MARK: - Weather Detail View Controller
class WeatherDetailViewController: UIViewController {
    
    private let weather: DisplayWeather
    private let apiService: WeatherAPIServiceProtocol
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let containerView = UIView()
    
    private let cityNameLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let weatherIconImageView = UIImageView()
    
    private let detailCardsStackView = UIStackView()
    
    // MARK: - Init
    init(weather: DisplayWeather, apiService: WeatherAPIServiceProtocol) {
        self.weather = weather
        self.apiService = apiService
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
        populateData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.prefersLargeTitles = false
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = weather.cityName
        
        // Configure scroll view
        scrollView.showsVerticalScrollIndicator = true
        view.addSubview(scrollView)
        scrollView.addSubview(containerView)
        
        // Configure city name label
        cityNameLabel.font = .systemFont(ofSize: 24, weight: .bold)
        cityNameLabel.textAlignment = .center
        containerView.addSubview(cityNameLabel)
        
        // Configure description label
        descriptionLabel.font = .systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textAlignment = .center
        descriptionLabel.textColor = .secondaryLabel
        containerView.addSubview(descriptionLabel)
        
        // Configure weather icon
        weatherIconImageView.contentMode = .scaleAspectFit
        containerView.addSubview(weatherIconImageView)
        
        // Configure detail cards stack
        detailCardsStackView.axis = .vertical
        detailCardsStackView.spacing = 12
        detailCardsStackView.distribution = .fillEqually
        containerView.addSubview(detailCardsStackView)
    }
    
    private func setupConstraints() {
        // Scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // Container view
        containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            containerView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])
        
        // City name label
        cityNameLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            cityNameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            cityNameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            cityNameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])
        
        // Description label
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            descriptionLabel.topAnchor.constraint(equalTo: cityNameLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])
        
        // Weather icon
        weatherIconImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            weatherIconImageView.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 16),
            weatherIconImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            weatherIconImageView.widthAnchor.constraint(equalToConstant: 120),
            weatherIconImageView.heightAnchor.constraint(equalToConstant: 120)
        ])
        
        // Detail cards stack
        detailCardsStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            detailCardsStackView.topAnchor.constraint(equalTo: weatherIconImageView.bottomAnchor, constant: 32),
            detailCardsStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            detailCardsStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            detailCardsStackView.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -16)
        ])
    }
    
    // MARK: - Data Population
    
    private func populateData() {
        cityNameLabel.text = "\(weather.cityName), \(weather.country)"
        descriptionLabel.text = weather.description.capitalized
        
        // Load icon
        loadWeatherIcon()
        
        // Create detail cards
        createDetailCards()
    }
    
    private func loadWeatherIcon() {
        Task {
            do {
                let imageData = try await apiService.fetchWeatherIcon(weather.iconCode)
                await MainActor.run {
                    self.weatherIconImageView.image = UIImage(data: imageData)
                }
            } catch {
                print("Failed to load icon: \(error)")
            }
        }
    }
    
    private func createDetailCards() {
        let details: [(String, String)] = [
            ("Temperature", String(format: "%.0f°C", weather.temperature)),
            ("Feels Like", String(format: "%.0f°C", weather.feelsLike)),
            ("Humidity", String(format: "%d%%", weather.humidity)),
            ("Pressure", String(format: "%d hPa", weather.pressure)),
            ("Wind Speed", String(format: "%.1f m/s", weather.windSpeed)),
            ("Min/Max", String(format: "%.0f°C / %.0f°C", weather.tempMin, weather.tempMax))
        ]
        
        for (title, value) in details {
            let cardView = createDetailCard(title: title, value: value)
            detailCardsStackView.addArrangedSubview(cardView)
        }
    }
    
    private func createDetailCard(title: String, value: String) -> UIView {
        let cardView = UIView()
        cardView.backgroundColor = .secondarySystemBackground
        cardView.layer.cornerRadius = 8
        cardView.layer.masksToBounds = true
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .secondaryLabel
        cardView.addSubview(titleLabel)
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 20, weight: .bold)
        valueLabel.textColor = .label
        cardView.addSubview(valueLabel)
        
        // Constraints
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.heightAnchor.constraint(equalToConstant: 80).isActive = true
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            valueLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            valueLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16)
        ])
        
        return cardView
    }
}
