import Foundation

/// Centralized app configuration management
/// This class handles all environment-specific settings and API configurations
@MainActor
class AppConfiguration {
    
    // MARK: - Singleton
    static let shared = AppConfiguration()
    
    // MARK: - Private Initializer
    private init() {}
    
    // MARK: - Weather API Configuration
    var weatherAPIKey: String {
        let rawApiKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String ?? ""
        
        guard !rawApiKey.isEmpty,
              rawApiKey != "$(WEATHER_API_KEY)" else {
            Logger.error("WEATHER_API_KEY not configured. Please set it in Xcode build settings.", category: .network)
            fatalError("WEATHER_API_KEY not found in Info.plist. Please configure your API key in Xcode build settings.")
        }
        return rawApiKey
    }
    
    var weatherBaseURL: String {
        let rawBaseURL = Bundle.main.object(forInfoDictionaryKey: "WEATHER_BASE_URL") as? String ?? ""
        
        guard !rawBaseURL.isEmpty,
              rawBaseURL != "$(WEATHER_BASE_URL)" else {
            Logger.error("WEATHER_BASE_URL not configured. Please set it in Xcode build settings.", category: .network)
            fatalError("WEATHER_BASE_URL not found in Info.plist. Please configure your base URL in Xcode build settings.")
        }
        return rawBaseURL
    }
    
    // MARK: - Weather API Endpoints
    var weatherForecastEndpoint: String {
        return "\(weatherBaseURL)/forecast.json"
    }
    
    // MARK: - API Parameters
    var forecastDays: Int {
        return 7
    }
    
    var weatherAPIParameters: [String: String] {
        return [
            "days": "\(forecastDays)",
            "aqi": "no",
            "alerts": "no"
        ]
    }
    
    // MARK: - Debug Configuration
    var isDebugMode: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    // MARK: - App Configuration
    var appName: String {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "ToDoWeather"
    }
    
    var appVersion: String {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }
}
