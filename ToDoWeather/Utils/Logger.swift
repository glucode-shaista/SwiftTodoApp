import Foundation
import os.log

/// Centralized logging system for the ToDoWeather app
final class Logger {
    
    // MARK: - Log Categories
    static let weather = OSLog(subsystem: "com.todoweather.app", category: "Weather")
    static let location = OSLog(subsystem: "com.todoweather.app", category: "Location")
    static let data = OSLog(subsystem: "com.todoweather.app", category: "Data")
    static let network = OSLog(subsystem: "com.todoweather.app", category: "Network")
    static let ui = OSLog(subsystem: "com.todoweather.app", category: "UI")
    static let error = OSLog(subsystem: "com.todoweather.app", category: "Error")
    
    // MARK: - Log Levels
    
    /// Debug level logging (development only)
    static func debug(_ message: String, category: LogCategory = .general, file: String = #file, function: String = #function, line: Int = #line) {
        #if DEBUG
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        os_log("%{public}@", log: category.osLog, type: .debug, logMessage)
        #endif
    }
    
    /// Info level logging
    static func info(_ message: String, category: LogCategory = .general, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        os_log("%{public}@", log: category.osLog, type: .info, logMessage)
    }
    
    /// Warning level logging
    static func warning(_ message: String, category: LogCategory = .general, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        os_log("%{public}@", log: category.osLog, type: .default, logMessage)
    }
    
    /// Error level logging
    static func error(_ message: String, category: LogCategory = .error, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        os_log("%{public}@", log: category.osLog, type: .error, logMessage)
    }
    
    /// Error logging with Error object
    static func error(_ error: Error, context: String = "", category: LogCategory = .error, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(context.isEmpty ? "" : "\(context): ")\(error.localizedDescription)"
        os_log("%{public}@", log: category.osLog, type: .error, logMessage)
        
        // Log recovery suggestion if available
        if let appError = error as? AppError, let recovery = appError.recoverySuggestion {
            let recoveryMessage = "[\(fileName):\(line)] \(function) - Recovery: \(recovery)"
            os_log("%{public}@", log: category.osLog, type: .info, recoveryMessage)
        }
    }
    
    // MARK: - Convenience Methods
    
    /// Log API requests (without sensitive data)
    static func apiRequest(_ endpoint: String, parameters: [String: String] = [:]) {
        let safeParams = parameters.filter { !$0.key.lowercased().contains("key") }
        let message = "API Request: \(endpoint)\(safeParams.isEmpty ? "" : " | Params: \(safeParams)")"
        debug(message, category: .network)
    }
    
    /// Log API responses
    static func apiResponse(_ endpoint: String, statusCode: Int, responseTime: TimeInterval? = nil) {
        let timeInfo = responseTime.map { " | Time: \(String(format: "%.2f", $0))s" } ?? ""
        let message = "API Response: \(endpoint) | Status: \(statusCode)\(timeInfo)"
        info(message, category: .network)
    }
    
    /// Log user actions
    static func userAction(_ action: String, details: String = "") {
        let message = "User Action: \(action)\(details.isEmpty ? "" : " | \(details)")"
        info(message, category: .ui)
    }
    
    /// Log data operations
    static func dataOperation(_ operation: String, entity: String, success: Bool) {
        let message = "Data \(operation): \(entity) | Success: \(success)"
        info(message, category: .data)
    }
}

// MARK: - Log Categories

enum LogCategory {
    case general
    case weather
    case location
    case data
    case network
    case ui
    case error
    
    var osLog: OSLog {
        switch self {
        case .general:
            return OSLog(subsystem: "com.todoweather.app", category: "General")
        case .weather:
            return Logger.weather
        case .location:
            return Logger.location
        case .data:
            return Logger.data
        case .network:
            return Logger.network
        case .ui:
            return Logger.ui
        case .error:
            return Logger.error
        }
    }
}

// MARK: - Convenience Extensions

extension Logger {
    /// Log weather-related events
    static func weather(_ message: String, level: LogLevel = .info) {
        switch level {
        case .debug: debug(message, category: .weather)
        case .info: info(message, category: .weather)
        case .warning: warning(message, category: .weather)
        case .error: error(message, category: .weather)
        }
    }
    
    /// Log location-related events
    static func location(_ message: String, level: LogLevel = .info) {
        switch level {
        case .debug: debug(message, category: .location)
        case .info: info(message, category: .location)
        case .warning: warning(message, category: .location)
        case .error: error(message, category: .location)
        }
    }
    
    /// Log network-related events
    static func network(_ message: String, level: LogLevel = .info) {
        switch level {
        case .debug: debug(message, category: .network)
        case .info: info(message, category: .network)
        case .warning: warning(message, category: .network)
        case .error: error(message, category: .network)
        }
    }
}

enum LogLevel {
    case debug
    case info
    case warning
    case error
}

