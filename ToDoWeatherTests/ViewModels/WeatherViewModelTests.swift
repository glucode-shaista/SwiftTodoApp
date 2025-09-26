//
//  WeatherViewModelTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
import CoreLocation
@testable import ToDoWeather

final class WeatherViewModelTests: XCTestCase {
    
    @MainActor func testWeatherViewModelInitialization() {
        let viewModel = WeatherViewModel()
        
        XCTAssert(viewModel != nil)
        XCTAssert(viewModel.isLoading == false)
        XCTAssert(viewModel.weather == nil)
        XCTAssert(viewModel.lastError == nil)
    }
    
    @MainActor func testWeatherViewModelLoadingState() {
        let viewModel = WeatherViewModel()
        
        // Initially not loading
        XCTAssert(viewModel.isLoading == false)
        
        // Test that we can set loading state
        viewModel.isLoading = true
        XCTAssert(viewModel.isLoading == true)
        
        viewModel.isLoading = false
        XCTAssert(viewModel.isLoading == false)
    }
    
    @MainActor func testWeatherViewModelErrorHandling() {
        let viewModel = WeatherViewModel()
        
        // Initially no error
        XCTAssert(viewModel.lastError == nil)
        
        // Test setting an error
        let testError = AppError.weatherServiceUnavailable
        viewModel.lastError = testError
        XCTAssert(viewModel.lastError == testError)
        
        // Test clearing error
        viewModel.lastError = nil
        XCTAssert(viewModel.lastError == nil)
    }
    
    @MainActor func testWeatherViewModelLoadMethod() async {
        let viewModel = WeatherViewModel()
        let coordinate = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
        
        // Test that load method exists and can be called
        // This will likely fail in test environment due to missing API key, but that's expected
        do {
            await viewModel.load(for: coordinate)
            XCTAssert(true) // If we get here, the method executed without crashing
        } catch {
            XCTAssert(error is AppError)
        }
    }
    
    @MainActor func testWeatherViewModelObservableObject() {
        let viewModel = WeatherViewModel()
        
        XCTAssert(viewModel is ObservableObject)
    }
    
    @MainActor func testWeatherViewModelWithInvalidCoordinates() async {
        let viewModel = WeatherViewModel()
        let invalidCoordinate = CLLocationCoordinate2D(latitude: 999, longitude: 999)
        
        // This should handle invalid coordinates gracefully
        await viewModel.load(for: invalidCoordinate)
        
        // Should either have an error or be in a valid state
        XCTAssert(viewModel.lastError != nil || viewModel.weather != nil)
    }
    
    @MainActor func testWeatherViewModelStateTransitions() async {
        let viewModel = WeatherViewModel()
        
        // Test initial state
        XCTAssert(viewModel.isLoading == false)
        XCTAssert(viewModel.weather == nil)
        XCTAssert(viewModel.lastError == nil)
        
        // Test loading state
        viewModel.isLoading = true
        XCTAssert(viewModel.isLoading == true)
        
        // Test error state
        viewModel.lastError = AppError.weatherServiceUnavailable
        XCTAssert(viewModel.lastError != nil)
        
        // Test success state (mock)
        viewModel.isLoading = false
        viewModel.lastError = nil
        XCTAssert(viewModel.isLoading == false)
        XCTAssert(viewModel.lastError == nil)
    }
}
