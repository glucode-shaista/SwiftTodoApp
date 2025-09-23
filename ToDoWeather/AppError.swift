import Foundation

/// Centralized error handling for the ToDoWeather app
enum AppError: LocalizedError, Equatable {
    // MARK: - Weather Errors
    case weatherServiceUnavailable
    case weatherDataInvalid
    case weatherLocationUnavailable
    case weatherAPILimitExceeded
    case weatherNetworkError(underlying: NetworkError)
    
    // MARK: - Location Errors
    case locationPermissionDenied
    case locationServiceDisabled
    case locationTimeout
    case locationUnavailable
    
    // MARK: - Data Errors
    case dataSaveFailed
    case dataLoadFailed
    case dataCorrupted
    
    // MARK: - Configuration Errors
    case configurationMissing
    case configurationInvalid
    
    // MARK: - Network Errors
    case networkUnavailable
    case networkTimeout
    case networkConnectionFailed
    
    var errorDescription: String? {
        switch self {
        // Weather Errors
        case .weatherServiceUnavailable:
            return "Weather service is temporarily unavailable. Please try again later."
        case .weatherDataInvalid:
            return "Unable to process weather data. Please refresh the app."
        case .weatherLocationUnavailable:
            return "Unable to determine your location. Please check location settings."
        case .weatherAPILimitExceeded:
            return "Weather service limit reached. Please try again in a few minutes."
        case .weatherNetworkError(let networkError):
            return "Weather data unavailable: \(networkError.localizedDescription)"
            
        // Location Errors
        case .locationPermissionDenied:
            return "Location access is required for weather updates. Please enable location access in Settings."
        case .locationServiceDisabled:
            return "Location services are disabled. Please enable them in Settings."
        case .locationTimeout:
            return "Location request timed out. Please try again."
        case .locationUnavailable:
            return "Unable to determine your current location."
            
        // Data Errors
        case .dataSaveFailed:
            return "Failed to save your data. Please try again."
        case .dataLoadFailed:
            return "Failed to load your data. Please restart the app."
        case .dataCorrupted:
            return "Your data appears to be corrupted. Please restart the app."
            
        // Configuration Errors
        case .configurationMissing:
            return "App configuration is missing. Please reinstall the app."
        case .configurationInvalid:
            return "App configuration is invalid. Please contact support."
            
        // Network Errors
        case .networkUnavailable:
            return "No internet connection. Please check your network settings."
        case .networkTimeout:
            return "Request timed out. Please check your connection and try again."
        case .networkConnectionFailed:
            return "Connection failed. Please check your internet connection."
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .weatherServiceUnavailable, .weatherAPILimitExceeded:
            return "Pull down to refresh or try again in a few minutes."
        case .weatherLocationUnavailable, .locationPermissionDenied, .locationServiceDisabled:
            return "Go to Settings > Privacy & Security > Location Services and enable location access for ToDoWeather."
        case .locationTimeout, .locationUnavailable:
            return "Try moving to an area with better GPS signal or restart the app."
        case .dataSaveFailed, .dataLoadFailed:
            return "Try restarting the app or check available storage space."
        case .dataCorrupted:
            return "Your data will be reset. Any unsaved changes will be lost."
        case .networkUnavailable, .networkTimeout, .networkConnectionFailed:
            return "Check your Wi-Fi or cellular connection and try again."
        case .configurationMissing, .configurationInvalid:
            return "Please reinstall the app from the App Store."
        case .weatherDataInvalid, .weatherNetworkError:
            return "Pull down to refresh or restart the app."
        }
    }
    
    var isRetryable: Bool {
        switch self {
        case .weatherServiceUnavailable, .weatherAPILimitExceeded, .weatherNetworkError, .locationTimeout, .locationUnavailable, .dataSaveFailed, .networkUnavailable, .networkTimeout, .networkConnectionFailed:
            return true
        case .weatherDataInvalid, .weatherLocationUnavailable, .locationPermissionDenied, .locationServiceDisabled, .dataLoadFailed, .dataCorrupted, .configurationMissing, .configurationInvalid:
            return false
        }
    }
    
    // MARK: - Equatable Implementation
    static func == (lhs: AppError, rhs: AppError) -> Bool {
        switch (lhs, rhs) {
        case (.weatherServiceUnavailable, .weatherServiceUnavailable),
             (.weatherDataInvalid, .weatherDataInvalid),
             (.weatherLocationUnavailable, .weatherLocationUnavailable),
             (.weatherAPILimitExceeded, .weatherAPILimitExceeded),
             (.locationPermissionDenied, .locationPermissionDenied),
             (.locationServiceDisabled, .locationServiceDisabled),
             (.locationTimeout, .locationTimeout),
             (.locationUnavailable, .locationUnavailable),
             (.dataSaveFailed, .dataSaveFailed),
             (.dataLoadFailed, .dataLoadFailed),
             (.dataCorrupted, .dataCorrupted),
             (.configurationMissing, .configurationMissing),
             (.configurationInvalid, .configurationInvalid),
             (.networkUnavailable, .networkUnavailable),
             (.networkTimeout, .networkTimeout),
             (.networkConnectionFailed, .networkConnectionFailed):
            return true
        case (.weatherNetworkError(let lhsError), .weatherNetworkError(let rhsError)):
            return lhsError == rhsError
        default:
            return false
        }
    }
}

/// Network-specific errors
enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case noData
    case decodingFailed
    case serverError(Int)
    case clientError(Int)
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid request URL"
        case .noData:
            return "No data received from server"
        case .decodingFailed:
            return "Failed to parse server response"
        case .serverError(let code):
            return "Server error (\(code))"
        case .clientError(let code):
            return "Client error (\(code))"
        case .unknown(let error):
            return error.localizedDescription
        }
    }
    
    // MARK: - Equatable Implementation
    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.noData, .noData),
             (.decodingFailed, .decodingFailed):
            return true
        case (.serverError(let lhsCode), .serverError(let rhsCode)):
            return lhsCode == rhsCode
        case (.clientError(let lhsCode), .clientError(let rhsCode)):
            return lhsCode == rhsCode
        case (.unknown(let lhsError), .unknown(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        default:
            return false
        }
    }
}

/// Error handling utilities
struct ErrorHandler {
    /// Convert system errors to app errors
    static func mapToAppError(_ error: Error) -> AppError {
        if let appError = error as? AppError {
            return appError
        }
        
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return .networkUnavailable
            case .timedOut:
                return .networkTimeout
            case .cannotConnectToHost, .cannotFindHost:
                return .networkConnectionFailed
            default:
                return .weatherNetworkError(underlying: .unknown(error))
            }
        }
        
        if error is DecodingError {
            return .weatherDataInvalid
        }
        
        return .weatherNetworkError(underlying: .unknown(error))
    }
    
    /// Log error using proper logging system
    static func logError(_ error: Error, context: String = "") {
        Logger.error(error, context: context, category: .error)
    }
}
