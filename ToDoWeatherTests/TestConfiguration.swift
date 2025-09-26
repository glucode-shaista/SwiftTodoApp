//
//  TestConfiguration.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import Foundation
import CoreLocation
@testable import ToDoWeather

/// Test configuration and utilities for unit testing
struct TestConfiguration {
    
    /// Test API key for testing purposes
    static let testAPIKey = "test_api_key_for_testing"
    
    /// Test base URL for testing purposes
    static let testBaseURL = "https://api.test.com/v1"
    
    /// Test coordinates for testing
    static let testCoordinates = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
    
    /// Test task data for testing
    static let testTaskTitle = "Test Task"
    static let testTaskDetails = "Test Task Details"
    
    /// Test error scenarios
    static let testError = AppError.weatherServiceUnavailable
    
    /// Test configuration values
    static let testForecastDays = 7
    static let testTimeout = 30.0
    
    /// Helper method to create test TaskItem
    static func createTestTask(
        title: String = testTaskTitle,
        details: String? = testTaskDetails,
        isCompleted: Bool = false,
        category: TaskCategory = .personal
    ) -> TaskItem {
        return TaskItem(
            title: title,
            details: details,
            isCompleted: isCompleted,
            category: category
        )
    }
    
    /// Helper method to create test coordinates
    static func createTestCoordinates(
        latitude: Double = 37.7749,
        longitude: Double = -122.4194
    ) -> CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    /// Helper method to create test error
    static func createTestError(_ errorType: AppError = testError) -> AppError {
        return errorType
    }
    
    /// Test environment setup
    static func setupTestEnvironment() {
        // Setup test environment if needed
        Logger.info("Test environment setup", category: .general)
    }
    
    /// Test environment cleanup
    static func cleanupTestEnvironment() {
        // Cleanup test environment if needed
        Logger.info("Test environment cleanup", category: .general)
    }
}
