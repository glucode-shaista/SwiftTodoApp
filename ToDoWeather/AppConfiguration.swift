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
        guard let apiKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String else {
            fatalError("WEATHER_API_KEY not found in Info.plist. Please configure your API key.")
        }
        // Don't log API key for security
        //print("🔍 AppConfiguration - API Key: [REDACTED]")
        return apiKey
    }
    
    var weatherBaseURL: String {
        guard let baseURL = Bundle.main.object(forInfoDictionaryKey: "WEATHER_BASE_URL") as? String else {
            fatalError("WEATHER_BASE_URL not found in Info.plist. Please configure your base URL.")
        }
        return baseURL
    }
    
    // MARK: - Weather API Endpoints
    var weatherForecastEndpoint: String {
        return "\(weatherBaseURL)/forecast.json"
    }
    
    // MARK: - API Parameters
    var weatherAPIParameters: [String: String] {
        return [
            "days": "7",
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
