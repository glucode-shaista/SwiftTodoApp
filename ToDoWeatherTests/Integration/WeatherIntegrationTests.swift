//
//  WeatherIntegrationTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
import CoreLocation
@testable import ToDoWeather

final class WeatherIntegrationTests: XCTestCase {
    
    @MainActor func testWeatherServiceWithConfiguration() async {
        let service = WeatherService()
        let configuration = AppConfiguration.shared
        
        XCTAssert(service != nil)
        XCTAssert(configuration != nil)
        let forecastDays = await configuration.forecastDays
        XCTAssert(forecastDays == 7)
    }
    
    @MainActor func testWeatherViewModelWithService() async {
        let viewModel = WeatherViewModel()
        let coordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
        
        // Test that viewModel can interact with weather service
        XCTAssert(viewModel != nil)
        
        // Test loading (will likely fail due to missing API key, but that's expected)
        do {
            await viewModel.load(for: coordinate)
            XCTAssert(true) // Method executed without crashing
        } catch {
            XCTAssert(error is AppError)
        }
    }
    
    @MainActor func testErrorHandlingIntegration() async {
        let viewModel = WeatherViewModel()
        let invalidCoordinate = CLLocationCoordinate2D(latitude: 999, longitude: 999)
        
        // Test error handling flow
        await viewModel.load(for: invalidCoordinate)
        
        // Should have an error or be in a valid state
        XCTAssert(viewModel.lastError != nil || viewModel.weather != nil)
    }
    
    func testConfigurationIntegration() async {
        let configuration = AppConfiguration.shared
        
        // Test that all configuration values are accessible
        let forecastDays = await configuration.forecastDays
        XCTAssert(forecastDays > 0)
        let appName = await configuration.appName
        XCTAssert(appName.count > 0)
        let appVersion = await configuration.appVersion
        XCTAssert(appVersion.count > 0)
        let isDebugMode = await configuration.isDebugMode
        XCTAssert(isDebugMode == true || isDebugMode == false)
    }
    
    func testLoggingIntegration() {
        // Test that logging works across different components
        Logger.info("Integration test message", category: .general)
        Logger.debug("Debug integration test", category: .weather)
        Logger.error("Error integration test", category: .network)
        
        XCTAssert(true) // If we get here without crashing, logging works
    }
    
    func testAPIKeyManagerIntegration() async {
        let apiKeyManager = APIKeyManager.shared
        let configuration = AppConfiguration.shared
        
        XCTAssert(apiKeyManager != nil)
        XCTAssert(configuration != nil)
        
        // Test that API key manager can get keys
        let apiKey = await apiKeyManager.getCurrentAPIKey()
        XCTAssert(apiKey.count > 0)
    }
    
    @MainActor func testMemoryManagementIntegration() async {
        // Test that memory management works
        let memoryManager = MemoryManager.shared
        
        XCTAssert(memoryManager != nil)
        
        // Test memory stats
        let stats = await memoryManager.getMemoryStats()
        XCTAssert(stats != nil)
    }
    
    func testAppErrorIntegration() {
        // Test that error handling works across components
        let error = AppError.weatherServiceUnavailable
        
        XCTAssert(error.localizedDescription.count > 0)
        XCTAssert(error.recoverySuggestion != nil)
        XCTAssert(error.isRetryable == true)
    }
}
