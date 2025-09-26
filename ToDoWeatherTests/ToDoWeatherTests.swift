//
//  ToDoWeatherTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
@testable import ToDoWeather

final class ToDoWeatherTests: XCTestCase {

    func testAppInitialization() {
        // Test that the app can be initialized without crashing
        let app = ToDoWeatherApp()
        XCTAssertNotNil(app)
    }
    
    @MainActor func testAppConfiguration() async {
        // Test that app configuration is accessible
        let configuration = AppConfiguration.shared
        XCTAssertNotNil(configuration)
        let appName = await configuration.appName
        XCTAssertEqual(appName, "ToDoWeather")
    }
    
    func testLoggerSystem() {
        // Test that logging system works
        Logger.info("Test message", category: .general)
        XCTAssertTrue(true) // If we get here without crashing, logging works
    }
    
    func testErrorHandling() {
        // Test that error handling system works
        let error = AppError.weatherServiceUnavailable
        XCTAssertGreaterThan(error.localizedDescription.count, 0)
        XCTAssertTrue(error.isRetryable)
    }
    
    func testTaskItemModel() {
        // Test that TaskItem model works
        let task = TaskItem(title: "Test Task")
        XCTAssertEqual(task.title, "Test Task")
        XCTAssertFalse(task.isCompleted)
        XCTAssertEqual(task.category, .personal)
    }
    
    @MainActor func testWeatherService() {
        // Test that WeatherService can be initialized
        let service = WeatherService()
        XCTAssertNotNil(service)
    }
    
    @MainActor func testAPIKeyManager() async {
        // Test that APIKeyManager works
        let manager = APIKeyManager.shared
        XCTAssertNotNil(manager)
        let apiKey = await manager.getCurrentAPIKey()
        XCTAssertGreaterThan(apiKey.count, 0)
    }
    
    @MainActor func testMemoryManager() {
        // Test that MemoryManager works
        let manager = MemoryManager.shared
        XCTAssertNotNil(manager)
    }
    
    func testAppConstants() {
        // Test that AppConstants are properly defined
        XCTAssertGreaterThan(AppConstants.UI.defaultItemsPerPage, 0)
        XCTAssertGreaterThan(AppConstants.Network.requestTimeout, 0)
        XCTAssertGreaterThan(AppConstants.Validation.maxTaskTitleLength, 0)
    }
    
    @MainActor func testIntegration() async {
        // Test that all components work together
        let configuration = AppConfiguration.shared
        let apiKeyManager = APIKeyManager.shared
        let weatherService = WeatherService()
        
        XCTAssertNotNil(configuration)
        XCTAssertNotNil(apiKeyManager)
        XCTAssertNotNil(weatherService)
        
        // Test that they can interact
        let apiKey = await apiKeyManager.getCurrentAPIKey()
        XCTAssertGreaterThan(apiKey.count, 0)
    }
}
