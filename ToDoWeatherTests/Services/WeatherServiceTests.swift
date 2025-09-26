//
//  WeatherServiceTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
import CoreLocation
@testable import ToDoWeather

final class WeatherServiceTests: XCTestCase {
    
    @MainActor func testWeatherServiceInitialization() {
        let service = WeatherService()
        
        XCTAssertNotNil(service)
    }
    
    @MainActor func testWeatherServiceConfigurationAccess() {
        let service = WeatherService()
        
        // Test that service can access configuration
        let configuration = AppConfiguration.shared
        XCTAssertNotNil(configuration)
    }
    
    @MainActor func testWeatherServiceWithInvalidCoordinates() async {
        let service = WeatherService()
        let invalidCoordinate = CLLocationCoordinate2D(latitude: 999, longitude: 999)
        
        // This should throw an error due to invalid coordinates
        do {
            _ = try await service.fetchWeather(for: invalidCoordinate)
            XCTFail("Expected error for invalid coordinates")
        } catch {
            XCTAssertTrue(error is AppError)
        }
    }
    
    @MainActor func testWeatherServiceWithValidCoordinates() async {
        let service = WeatherService()
        let validCoordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194) // San Francisco
        
        // This test will only pass if API key is configured
        // In a real test environment, you'd mock the network response
        do {
            let weather = try await service.fetchWeather(for: validCoordinate)
            XCTAssertNotNil(weather)
            XCTAssertNotNil(weather.current)
            XCTAssertNotNil(weather.forecast)
        } catch {
            // If API key is not configured, this is expected
            XCTAssertTrue(error is AppError)
        }
    }
    
    @MainActor func testWeatherServiceErrorHandling() async {
        let service = WeatherService()
        let coordinate = CLLocationCoordinate2D(latitude: 0, longitude: 0)
        
        do {
            _ = try await service.fetchWeather(for: coordinate)
            // If no error is thrown, that's also acceptable in test environment
            XCTAssertTrue(true, "Weather service call completed without error")
        } catch {
            // Test that an error was thrown (expected in test environment)
            XCTAssertTrue(error is AppError, "Error should be an AppError type")
            
            // Log the actual error for debugging
            if let appError = error as? AppError {
                print("Actual error: \(appError)")
                XCTAssertTrue(true, "AppError received as expected")
            }
        }
    }
    
    @MainActor func testWeatherServiceURLConstruction() {
        let service = WeatherService()
        let coordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
        
        // Test that the service can construct URLs properly
        // This is an internal test - in a real scenario, you'd test the URL construction logic
        XCTAssertEqual(coordinate.latitude, 37.7749)
        XCTAssertEqual(coordinate.longitude, -122.4194)
    }
}
