//
//  WeatherService.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

//import Foundation
//
//class WeatherService {
//    private let apiKey = "YOUR_API_KEY"
//    private let baseURL = "https://api.weatherapi.com/v1"
//    
//    func fetchWeather(for location: String) async throws -> WeatherResponse {
//        let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(location)&days=7&aqi=no&alerts=no"
//        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
//        
//        let (data, _) = try await URLSession.shared.data(from: url)
//        return try JSONDecoder().decode(WeatherResponse.self, from: data)
//    }
//}


//Exact Location
//import CoreLocation
//
//class WeatherService {
//    private let apiKey = "YOUR_API_KEY"
//    private let baseURL = "https://api.weatherapi.com/v1"
//    
//    func fetchWeather(for coordinate: CLLocationCoordinate2D) async throws -> WeatherResponse {
//        let query = "\(coordinate.latitude),\(coordinate.longitude)"
//        let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(query)&days=7&aqi=no&alerts=no"
//        
//        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
//        let (data, _) = try await URLSession.shared.data(from: url)
//        return try JSONDecoder().decode(WeatherResponse.self, from: data)
//    }
//}


//import CoreLocation
//
//enum WeatherServiceError: Error {
//    case invalidURL
//    case network(Error)
//    case decoding(Error)
//}
//
//class WeatherService {
//    private let apiKey = "c58e5d87bdc74404a6774912252406"
//    private let baseURL = "https://api.weatherapi.com/v1"
//    
//    func fetchWeather(for coordinate: CLLocationCoordinate2D) async throws -> WeatherResponse {
//        let query = "\(coordinate.latitude),\(coordinate.longitude)"
//        let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(query)&days=7&aqi=no&alerts=no"
//        
//        guard let url = URL(string: urlString) else { throw WeatherServiceError.invalidURL }
//        
//        do {
//            let (data, _) = try await URLSession.shared.data(from: url)
//            return try JSONDecoder().decode(WeatherResponse.self, from: data)
//        } catch let error as DecodingError {
//            throw WeatherServiceError.decoding(error)
//        } catch {
//            throw WeatherServiceError.network(error)
//        }
//    }
//}

//error try
//code 1
// import CoreLocation

// enum ToDoWeatherServiceError: Error {
//     case invalidURL
//     case invalidResponse
// }

// @MainActor
// class WeatherService {
//     private let apiKey: String
//     private let baseURL = "https://api.weatherapi.com/v1"
    
//     init() {
//         // Get API key from Info.plist
//         if let apiKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String {
//             self.apiKey = apiKey
//             print("✅ Using API key from Info.plist")
//         }
//         else {
//             // Fallback to hardcoded key for now (remove this later)
//             self.apiKey = "c58e5d87bdc74404a6774912252406"
               // *** Hardcoded API key in fallback ***
//             print("⚠️ Warning: Using fallback API key - Info.plist configuration not working")
//         }
//     }
    
//     func fetchWeather(for coordinate: CLLocationCoordinate2D) async throws -> WeatherResponse {
//         let query = "\(coordinate.latitude),\(coordinate.longitude)"
//         let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(query)&days=7&aqi=no&alerts=no"
        
//         print("Fetching weather from URL: \(urlString)") // log URL
           // **** exposes full URL with API key - remove URL logging ****
        
//         guard let url = URL(string: urlString) else { throw ToDoWeatherServiceError.invalidURL }
        
//         let (data, response) = try await URLSession.shared.data(from: url)
           // ***
//         if let httpResponse = response as? HTTPURLResponse {
//             print("HTTP Status Code: \(httpResponse.statusCode)") // log status
//         }
        
//         // Log raw response
           // *** exposes full response data - full url with api key ***
//         if let rawString = String(data: data, encoding: .utf8) {
//             print("Raw response: \(rawString)")
//         } else {
//             print("No readable data returned.")
//         }
        
//         // Decode JSON
//         do {
//             return try JSONDecoder().decode(WeatherResponse.self, from: data)
//         } catch {
//             print("Decoding error:", error)
//             throw error
//         }
//     }
// }

//code 2 - removed hardcoded API key and improved
// import CoreLocation

// enum ToDoWeatherServiceError: Error {
//     case invalidURL
//     case invalidResponse
// }

// @MainActor
// class WeatherService {
//     private let apiKey: String
//     private let baseURL: String
    
//     init() {
//         // Get API key from Info.plist
//         guard let apiKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String else {
//             fatalError("WEATHER_API_KEY not found in Info.plist. Please configure your API key.")
//         }
//         self.apiKey = apiKey
        
//         // Get base URL from Info.plist
//         guard let baseURL = Bundle.main.object(forInfoDictionaryKey: "WEATHER_BASE_URL") as? String else {
//             fatalError("WEATHER_BASE_URL not found in Info.plist. Please configure your base URL.")
//         }
//         self.baseURL = baseURL
//     }
    
//     func fetchWeather(for coordinate: CLLocationCoordinate2D) async throws -> WeatherResponse {
//         let query = "\(coordinate.latitude),\(coordinate.longitude)"
//         let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(query)&days=7&aqi=no&alerts=no"
        
//         guard let url = URL(string: urlString) else { throw ToDoWeatherServiceError.invalidURL }
        
//         let (data, response) = try await URLSession.shared.data(from: url)
        
//         guard let httpResponse = response as? HTTPURLResponse,
//               httpResponse.statusCode == 200 else {
//             throw ToDoWeatherServiceError.invalidResponse
//         }
        
//         do {
//             return try JSONDecoder().decode(WeatherResponse.self, from: data)
//         } catch {
//             throw ToDoWeatherServiceError.invalidResponse
//         }
//     }
// }

//code 3 - using environment class
//import Foundation
//import CoreLocation
//import OSLog
//
//// Error handling is now centralized in AppError.swift
//
//@MainActor
//class WeatherService {
//    private let configuration = AppConfiguration.shared
//    
//    init() {
//        // App configuration is handled by the AppConfiguration class
//    }
//    
//    func fetchWeather(for coordinate: CLLocationCoordinate2D) async throws -> WeatherResponse {
//        let query = "\(coordinate.latitude),\(coordinate.longitude)"
//        
//        // Use secure API key manager
//        let apiKey = APIKeyManager.shared.getCurrentAPIKey()
//        let urlString = "\(configuration.weatherForecastEndpoint)?key=\(apiKey)&q=\(query)&days=7&aqi=no&alerts=no"
//        
//        // DEBUG: Log the actual URL being constructed
//        print("🔍 DEBUG: Weather API URL: \(urlString)")
//        print("🔍 DEBUG: API Key: '\(apiKey)'")
//        print("🔍 DEBUG: Base URL: '\(configuration.weatherBaseURL)'")
//        print("🔍 DEBUG: Endpoint: '\(configuration.weatherForecastEndpoint)'")
//
//        // Log API request (without sensitive data)
//        Logger.apiRequest("weather/forecast", parameters: ["q": query, "days": "7"])
//        
//        guard let url = URL(string: urlString) else {
//            Logger.error("Invalid weather API URL", category: .network)
//            print("❌ ERROR: Failed to create URL from: \(urlString)")
//            throw AppError.weatherServiceUnavailable
//        }
//        
//        do {
//            let startTime = Date()
//            // Use secure URLSession with certificate pinning
//            let (data, response) = try await SecureURLSession.shared.data(from: url)
//            let responseTime = Date().timeIntervalSince(startTime)
//            
//            guard let httpResponse = response as? HTTPURLResponse else {
//                Logger.error("Invalid HTTP response", category: .network)
//                throw AppError.weatherServiceUnavailable
//            }
//            
//            // Log API response
//            Logger.apiResponse("weather/forecast", statusCode: httpResponse.statusCode, responseTime: responseTime)
//            print("🔍 DEBUG: HTTP Status Code: \(httpResponse.statusCode)")
//            
//            switch httpResponse.statusCode {
//            case 200:
//                Logger.debug("Weather data received successfully", category: .weather)
//                break // Success
//            case 400:
//                Logger.warning("Weather location unavailable (400)", category: .weather)
//                print("❌ ERROR: Bad request - location might be invalid")
//                throw AppError.weatherLocationUnavailable
//            case 401:
//                Logger.error("Invalid API key (401)", category: .weather)
//                print("❌ ERROR: Invalid API key")
//                throw AppError.configurationInvalid
//            case 403:
//                Logger.warning("API access forbidden (403)", category: .weather)
//                print("❌ ERROR: API access forbidden - check API key permissions")
//                throw AppError.weatherAPILimitExceeded
//            case 429:
//                Logger.warning("API rate limit exceeded (429)", category: .weather)
//                print("❌ ERROR: Rate limit exceeded - too many requests")
//                throw AppError.weatherAPILimitExceeded
//            case 500...599:
//                Logger.error("Weather service error (\(httpResponse.statusCode))", category: .weather)
//                print("❌ ERROR: Server error (\(httpResponse.statusCode))")
//                throw AppError.weatherServiceUnavailable
//            default:
//                Logger.error("Unexpected weather service response (\(httpResponse.statusCode))", category: .weather)
//                print("❌ ERROR: Unexpected response (\(httpResponse.statusCode))")
//                throw AppError.weatherServiceUnavailable
//            }
//            
//            do {
//                let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
//                Logger.debug("Weather data decoded successfully", category: .weather)
//                return weatherResponse
//            } catch {
//                Logger.error(error, context: "Weather data decoding failed", category: .weather)
//                throw AppError.weatherDataInvalid
//            }
//            
//        } catch let error as AppError {
//            throw error
//        } catch {
//            let appError = ErrorHandler.mapToAppError(error)
//            Logger.error(appError, context: "Weather API request failed", category: .weather)
//            throw appError
//        }
//    }
//}


import Foundation
import CoreLocation
import OSLog

@MainActor
class WeatherService {
    private let configuration = AppConfiguration.shared
    
    init() {
        // App configuration is handled by the AppConfiguration class
    }
    
    func fetchWeather(for coordinate: CLLocationCoordinate2D) async throws -> WeatherResponse {
        // Use dev-friendly and secure APIKeyManager
        let apiKey = APIKeyManager.shared.getCurrentAPIKey()
        guard !apiKey.isEmpty else {
            Logger.error("Weather API key is empty", category: .network)
            throw AppError.configurationInvalid
        }
        
        // Construct valid URL
        let query = "\(coordinate.latitude),\(coordinate.longitude)"
        
        // For free plan, max 3 days forecast
        let forecastDays = min(configuration.forecastDays, 3)
        
        //TESTING: Uncomment below to test API error with invalid key
        let urlString = "\(configuration.weatherForecastEndpoint)?key=\(apiKey)&q=\(query)&days=\(forecastDays)&aqi=no&alerts=no"
      
        
        // DEBUG: Log the actual URL being constructed
        // print("🔍 DEBUG: Weather API URL: \(urlString)")
        // print("🔍 DEBUG: API Key: '\(apiKey)'")
        // print("🔍 DEBUG: Base URL: '\(configuration.weatherBaseURL)'")
        // print("🔍 DEBUG: Endpoint: '\(configuration.weatherForecastEndpoint)'")
        
        // Log API request (without sensitive data)
        Logger.apiRequest("weather/forecast", parameters: ["q": query, "days": "\(forecastDays)"])
        
        guard let url = URL(string: urlString) else {
            Logger.error("Invalid weather API URL: \(urlString)", category: .network)
            throw AppError.weatherServiceUnavailable
        }
        
        do {
            let startTime = Date()
            // Use secure URLSession with certificate pinning
            let (data, response) = try await SecureURLSession.shared.data(from: url)
            let responseTime = Date().timeIntervalSince(startTime)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                Logger.error("Invalid HTTP response", category: .network)
                throw AppError.weatherServiceUnavailable
            }
            
            // Log API response
            Logger.apiResponse("weather/forecast", statusCode: httpResponse.statusCode, responseTime: responseTime)
            
            switch httpResponse.statusCode {
            case 200:
                break // Success
            case 400:
                Logger.warning("Weather location unavailable (400)", category: .weather)
                throw AppError.weatherLocationUnavailable
            case 401:
                Logger.error("Invalid API key (401)", category: .weather)
                throw AppError.configurationInvalid
            case 403:
                Logger.warning("API access forbidden (403)", category: .weather)
                throw AppError.weatherAPILimitExceeded
            case 429:
                Logger.warning("API rate limit exceeded (429)", category: .weather)
                throw AppError.weatherAPILimitExceeded
            case 500...599:
                Logger.error("Weather service error (\(httpResponse.statusCode))", category: .weather)
                throw AppError.weatherServiceUnavailable
            default:
                Logger.error("Unexpected weather service response (\(httpResponse.statusCode))", category: .weather)
                throw AppError.weatherServiceUnavailable
            }
            
            // Decode JSON
            let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
            Logger.debug("Weather data decoded successfully", category: .weather)
            return weatherResponse
            
        } catch let error as AppError {
            throw error
        } catch {
            let appError = ErrorHandler.mapToAppError(error)
            Logger.error(appError, context: "Weather API request failed", category: .weather)
            throw appError
        }
    }
}
