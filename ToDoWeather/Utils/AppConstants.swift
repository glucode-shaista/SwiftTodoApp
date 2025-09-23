//
//  AppConstants.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import Foundation
import CoreLocation
import SwiftUI
import Charts

/// Centralized constants for the ToDoWeather app
struct AppConstants {
    
    // MARK: - UI Constants
    
    struct UI {
        // Spacing
        static let defaultSpacing: CGFloat = 20
        static let smallSpacing: CGFloat = 10
        static let largeSpacing: CGFloat = 15
        
        // Icon Sizes
        static let weatherIconSize: CGFloat = 50
        static let smallIconSize: CGFloat = 30
        static let dayLabelWidth: CGFloat = 50
        
        // Chart Dimensions
        static let chartHeight: CGFloat = 200
        
        // Animation Durations
        static let shortAnimationDuration: Double = 0.2
        static let mediumAnimationDuration: Double = 0.3
        static let longAnimationDuration: Double = 0.5
        
        // Pagination
        static let defaultItemsPerPage: Int = 20
        static let maxItemsPerPage: Int = 100
        static let paginationLoadDelay: TimeInterval = 0.5
    }
    
    // MARK: - Validation Constants
    
    struct Validation {
        // Character Limits
        static let maxTaskTitleLength = 100
        static let maxTaskDetailsLength = 500
        
        // Error Messages
        static let titleRequired = "Title is required"
        static let titleTooLong = "Title must be 100 characters or less"
        static let detailsTooLong = "Details must be 500 characters or less"
        static let duplicateTask = "A task with this title already exists"
        
        // Character Count Format
        static let characterCountFormat = "%d/%d characters"
    }
    
    // MARK: - Network Constants
    
    struct Network {
        // API Endpoints
        // Weather base URL is now loaded from configuration
        static let weatherIconBaseURL = "https:"
        
        // HTTP Status Codes
        static let successStatusCode = 200
        static let badRequestStatusCode = 400
        static let unauthorizedStatusCode = 401
        static let forbiddenStatusCode = 403
        static let tooManyRequestsStatusCode = 429
        static let serverErrorRange = 500...599
        
        // Cache Settings
        static let weatherDataCacheTimeInterval: TimeInterval = 300 // 5 minutes
        static let imageCacheCountLimit = 100
        static let imageCacheMemoryLimit = 50 * 1024 * 1024 // 50MB
        static let urlCacheMemoryLimit = 20 * 1024 * 1024 // 20MB
        static let urlCacheDiskLimit = 100 * 1024 * 1024 // 100MB
        
        // Security & Performance
        static let requestTimeout: TimeInterval = 30.0
        static let resourceTimeout: TimeInterval = 60.0
        static let maxConnectionsPerHost: Int = 4
        
        // Certificate Pinning
        static let pinnedHosts = ["api.weatherapi.com"]
        static let certificatePinningEnabled = true
        
        // API Key Rotation
        static let keyRotationInterval: TimeInterval = 30 * 24 * 60 * 60 // 30 days
        static let keyExpirationWarningDays = 7 // Warn 7 days before expiration
    }
    
    // MARK: - Location Constants
    
    struct Location {
        // Debounce Settings
        static let debounceInterval: TimeInterval = 2.0 // 2 seconds
        static let minimumDistanceChange: CLLocationDistance = 100 // 100 meters
        static let locationRequestTimeout: TimeInterval = 10.0 // 10 seconds
        
        // Fallback Coordinates (Johannesburg)
        static let fallbackLatitude: CLLocationDegrees = -26.2041
        static let fallbackLongitude: CLLocationDegrees = 28.0473
        
        var fallbackCoordinate: CLLocationCoordinate2D {
            CLLocationCoordinate2D(latitude: AppConstants.Location.fallbackLatitude, longitude: AppConstants.Location.fallbackLongitude)
        }
    }
    
    // MARK: - User Interface Text
    
    struct Text {
        // Navigation Titles
        static let tasksTitle = "My Tasks"
        static let weatherTitle = "Weather"
        static let addTaskTitle = "Add Task"
        static let editTaskTitle = "Edit Task"
        
        // Section Headers
        static let taskInfoHeader = "Task Info"
        static let dailyForecastHeader = "Daily Forecast"
        static let hourlyForecastHeader = "Hourly Forecast"
        static let weeklyForecastHeader = "Weekly Forecast"
        
        // Button Labels
        static let addTaskButton = "Add Task"
        static let saveButton = "Save"
        static let saveChangesButton = "Save Changes"
        static let tryAgainButton = "Try Again"
        static let openSettingsButton = "Open Settings"
        static let dismissButton = "Dismiss"
        
        // Status Messages
        static let loadingWeather = "Loading weather…"
        static let loadingWeatherData = "Loading weather data"
        static let waitingForLocation = "Waiting for location…"
        static let gettingLocation = "Getting your location..."
        static let savingTask = "Saving..."
        static let savingChanges = "Saving..."
        static let deletingTask = "Deleting..."
        static let retryingOperation = "Retrying..."
        static let locationAccessDenied = "Location access denied. Please enable it in Settings."
        static let noPendingTasks = "No pending tasks"
        static let noCompletedTasks = "No completed tasks yet"
        
        // Form Labels
        static let taskTitleLabel = "Title"
        static let taskDetailsLabel = "Details (optional)"
        static let completedLabel = "Completed"
        static let taskFilterLabel = "Task filter"
        
        // Accessibility Labels
        static let weatherConditionIcon = "Weather condition icon"
        static let weatherIcon = "Weather icon"
        static let sunriseIcon = "Sunrise icon"
        static let sunsetIcon = "Sunset icon"
        static let rainIcon = "Rain icon"
        static let snowIcon = "Snow icon"
        static let errorIcon = "Error icon"
        static let taskTitleAccessibility = "Task title"
        static let taskDetailsAccessibility = "Task details"
        static let characterCountAccessibility = "Character count: %d out of %d"
        static let validationErrorAccessibility = "Validation error: %@"
        static let weatherDataLastUpdated = "Weather data last updated: %@"
        static let sunriseTime = "Sunrise time: %@"
        static let sunsetTime = "Sunset time: %@"
        static let temperatureRange = "Temperature range: %d to %d degrees Celsius"
        static let currentTemperature = "Current temperature: %d degrees Celsius"
        static let weatherCondition = "Weather condition: %@"
        static let chanceOfRain = "Chance of rain: %d percent"
        static let chanceOfSnow = "Chance of snow: %d percent"
        static let expandHourlyForecast = "Expand hourly forecast"
        static let collapseHourlyForecast = "Collapse hourly forecast"
        static let markAsComplete = "Mark as complete"
        static let markAsIncomplete = "Mark as incomplete"
        static let editTask = "Edit task: %@"
        static let addNewTask = "Add new task"
        static let saveNewTask = "Save new task"
        static let saveChanges = "Save changes"
        static let readyToSave = "Ready to save"
        static let cannotSave = "Cannot save - check validation errors"
        static let openSettings = "Open Settings"
        static let tryAgain = "Try again"
        static let dismissError = "Dismiss error"
        static let retryFailedOperation = "Retry the failed operation"
        static let closeErrorMessage = "Close this error message"
        static let enableLocationAccess = "Opens the Settings app to enable location access"
        static let createNewTask = "Tap to create a new task"
        static let editThisTask = "Tap to edit this task"
        static let toggleCompletionStatus = "Tap to toggle task completion status"
        static let enterTaskTitle = "Enter a descriptive title for your task"
        static let enterTaskDetails = "Enter additional details for your task (optional)"
        static let editTaskTitleHint = "Edit the title for this task"
        static let editTaskDetails = "Edit additional details for this task (optional)"
        static let markTaskCompleted = "Toggle to mark this task as completed when creating it"
        static let markTaskCompletedIncomplete = "Toggle to mark this task as completed or incomplete"
        static let saveTaskDetails = "Save the task with the entered details"
        static let saveTaskChanges = "Save the changes made to this task"
        static let switchTaskViews = "Switch between viewing pending tasks and completed tasks"
        static let pendingTasksList = "Pending tasks list"
        static let completedTasksList = "Completed tasks list"
        static let weeklyTemperatureChart = "Weekly temperature forecast chart"
        static let showsTemperatureForecast = "Shows maximum and minimum temperatures for the next 7 days"
        static let maximumTemperature = "Maximum temperature"
        static let minimumTemperature = "Minimum temperature"
        static let hourlyWeatherForecast = "Hourly weather forecast for today"
        static let sunriseAndSunsetTimes = "Sunrise and sunset times"
        static let locationAccessRequired = "Location access required"
        static let locationProblem = "Location problem"
        static let weatherUnavailable = "Weather unavailable"
        static let dataError = "Data error"
        static let configurationError = "Configuration error"
        static let networkError = "Network error"
        static let errorDescription = "Error description: %@"
        static let recoverySuggestion = "Recovery suggestion: %@"
        static let usingCachedWeatherData = "Using cached weather data for location"
        static let locationUpdateDebounced = "Location update debounced for %.1f seconds"
        static let locationChangeTooSmall = "Location change too small (%dm), ignoring"
        static let locationUpdatedAfterDebounce = "Location updated after debounce: %.6f, %.6f"
        static let imageLoadedFromCache = "Image loaded from cache: %@"
        static let imageLoadedFromNetwork = "Image loaded from network and cached: %@"
        static let imageCacheCleared = "Image cache cleared"
        static let failedToLoadImage = "Failed to load image: %@"
        static let weatherDataReceived = "Weather data received successfully"
        static let weatherLocationUnavailable = "Weather location unavailable (400)"
        static let weatherServiceError = "Weather service error (%d)"
        static let weatherDataDecoded = "Weather data decoded successfully"
        static let weatherDataDecodingFailed = "Weather data decoding failed"
        static let weatherAPIRequestFailed = "Weather API request failed"
        static let locationServicesDisabled = "Location services disabled"
        static let locationPermissionGranted = "Location permission granted, requesting location"
        static let locationPermissionDenied = "Location permission denied"
        static let locationReceived = "Location received: %.6f, %.6f"
        static let locationRequestFailed = "Location request failed"
        static let dataOperation = "Data %@: %@ | Success: %@"
        static let userAction = "User Action: %@"
        static let apiRequest = "API Request: %@?%@"
        static let apiResponse = "API Response: %@ - Status: %d - Time: %.2fs"
    }
    
    // MARK: - Error Messages
    
    struct ErrorMessages {
        static let weatherServiceUnavailable = "Weather service is temporarily unavailable. Please try again later."
        static let weatherAPILimitExceeded = "Weather service limit reached. Please try again in a few minutes."
        static let weatherDataInvalid = "Weather data unavailable: %@"
        static let locationPermissionDenied = "Location access is required for weather updates. Please enable location access in Settings."
        static let locationServiceDisabled = "Location services are disabled. Please enable them in Settings."
        static let locationTimeout = "Location request timed out. Please try again."
        static let dataSaveFailed = "Failed to save data. Please try again."
        static let dataLoadFailed = "Failed to load data. Please try again."
        static let dataCorrupted = "Data is corrupted. Please restart the app."
        static let configurationMissing = "App configuration is missing. Please contact support."
        static let configurationInvalid = "App configuration is invalid. Please contact support."
        static let networkUnavailable = "No internet connection. Please check your network settings."
        static let networkTimeout = "Network request timed out. Please try again."
        static let networkConnectionFailed = "Network connection failed. Please check your connection."
    }
    
    // MARK: - Recovery Suggestions
    
    struct RecoverySuggestions {
        static let checkNetworkConnection = "Check your Wi-Fi or cellular connection and try again."
        static let enableLocationAccess = "Go to Settings > Privacy & Security > Location Services and enable location access for ToDoWeather."
        static let enableLocationServices = "Go to Settings > Privacy & Security > Location Services and enable location services."
        static let tryAgainLater = "Please try again in a few minutes."
        static let restartApp = "Please restart the app and try again."
        static let contactSupport = "Please contact support if the problem persists."
    }
    
    // MARK: - Logging Categories
    
    struct Logging {
        static let subsystem = "com.todoweather.app"
        static let weatherCategory = "Weather"
        static let locationCategory = "Location"
        static let dataCategory = "Data"
        static let networkCategory = "Network"
        static let uiCategory = "UI"
        static let errorCategory = "Error"
        static let userActionCategory = "UserAction"
    }
    
    // MARK: - Date Formatting
    
    struct DateFormatting {
        static let relativeDateTimeStyle = RelativeDateTimeFormatter.UnitsStyle.full
        static let weekdayFormat = "E" // Mon, Tue, etc. (visual)
        static let weekdayFormatFull = "EEEE" // Monday, Tuesday, etc. (accessibility)
        static let dateFormat = "yyyy-MM-dd"
    }
    
    // MARK: - Chart Configuration
    
    struct Chart {
        //static let interpolationMethod = InterpolationMethod.catmullRom
        static let legendPosition = UnitPoint.bottom
        static let legendAlignment = Alignment.center
        static let axisLabelFont = Font.caption
    }
}
