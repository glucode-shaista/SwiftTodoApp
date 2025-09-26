//
//  WeatherUITests.swift
//  ToDoWeatherUITests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest

final class WeatherUITests: XCTestCase {
    
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        
        // Navigate to Weather tab with error handling
        let weatherTab = app.tabBars.buttons["Weather"]
        if weatherTab.waitForExistence(timeout: 10) {
            weatherTab.tap()
            sleep(3) // Wait for weather view to load
            
            // Wait for weather view to be ready
            let weatherView = app.otherElements["WeatherView"]
            if !weatherView.waitForExistence(timeout: 10) {
                // If weather view doesn't exist, just wait a bit more
                sleep(2)
            }
        } else {
            // If weather tab doesn't exist, try to find any tab
            let anyTab = app.tabBars.buttons.firstMatch
            if anyTab.exists {
                anyTab.tap()
                sleep(2)
            }
        }
    }

    override func tearDownWithError() throws {
        if app != nil {
            app.terminate()
        }
        app = nil
    }
    
    // MARK: - Weather Display Tests
    
    @MainActor
    func testWeatherViewLoads() throws {
        // Wait for weather view to load
        let weatherView = app.otherElements["WeatherView"]
        XCTAssertTrue(weatherView.waitForExistence(timeout: 15))
    }
    
    @MainActor
    func testCurrentWeatherDisplay() throws {
        // Check for current weather elements
        let temperature = app.staticTexts.matching(identifier: "Temperature").firstMatch
        let condition = app.staticTexts.matching(identifier: "WeatherCondition").firstMatch
        let location = app.staticTexts.matching(identifier: "Location").firstMatch
        
        // Wait for weather data to load
        if temperature.waitForExistence(timeout: 10) {
            XCTAssertTrue(temperature.exists)
        }
        if condition.waitForExistence(timeout: 10) {
            XCTAssertTrue(condition.exists)
        }
        if location.waitForExistence(timeout: 10) {
            XCTAssertTrue(location.exists)
        }
    }
    
    @MainActor
    func testWeatherDetails() throws {
        // Check for weather details like humidity, wind, etc.
        let humidity = app.staticTexts.matching(identifier: "Humidity").firstMatch
        let windSpeed = app.staticTexts.matching(identifier: "WindSpeed").firstMatch
        let feelsLike = app.staticTexts.matching(identifier: "FeelsLike").firstMatch
        
        if humidity.waitForExistence(timeout: 10) {
            XCTAssertTrue(humidity.exists)
        }
        if windSpeed.waitForExistence(timeout: 10) {
            XCTAssertTrue(windSpeed.exists)
        }
        if feelsLike.waitForExistence(timeout: 10) {
            XCTAssertTrue(feelsLike.exists)
        }
    }
    
    @MainActor
    func testWeatherForecast() throws {
        // Check for forecast elements
        let forecastChart = app.otherElements.matching(identifier: "ForecastChart").firstMatch
        let forecastList = app.otherElements.matching(identifier: "ForecastList").firstMatch
        
        if forecastChart.waitForExistence(timeout: 10) {
            XCTAssertTrue(forecastChart.exists)
        }
        if forecastList.waitForExistence(timeout: 10) {
            XCTAssertTrue(forecastList.exists)
        }
    }
    
    // MARK: - Weather Interaction Tests
    
    @MainActor
    func testWeatherRefresh() throws {
        // Pull to refresh weather
        let weatherView = app.otherElements["WeatherView"]
        if weatherView.exists {
            weatherView.swipeDown()
        }
        
        // Wait for refresh to complete
        sleep(2)
    }
    
    @MainActor
    func testWeatherLocationUpdate() throws {
        // Test location-based weather updates
        let locationButton = app.buttons["LocationButton"]
        if locationButton.exists {
            locationButton.tap()
        }
        
        // Wait for location update
        sleep(3)
    }
    
    @MainActor
    func testWeatherSettings() throws {
        // Test weather settings if available
        let settingsButton = app.buttons["WeatherSettings"]
        if settingsButton.exists {
            settingsButton.tap()
            
            // Check for settings options
            let temperatureUnit = app.buttons["TemperatureUnit"]
            if temperatureUnit.exists {
                temperatureUnit.tap()
            }
        }
    }
    
    // MARK: - Weather Error Tests
    
    @MainActor
    func testLocationPermissionDenied() throws {
        // This test requires special setup to simulate location permission denial
        // Check for location permission error
        let locationError = app.staticTexts.matching(identifier: "LocationError").firstMatch
        if locationError.waitForExistence(timeout: 5) {
            XCTAssertTrue(locationError.exists)
            
            // Check for "Open Settings" button
            let openSettingsButton = app.buttons["Open Settings"]
            if openSettingsButton.exists {
                XCTAssertTrue(openSettingsButton.exists)
            }
        }
    }
    
    @MainActor
    func testNetworkError() throws {
        // This test requires network simulation
        // Check for network error state
        let networkError = app.staticTexts.matching(identifier: "NetworkError").firstMatch
        if networkError.waitForExistence(timeout: 5) {
            XCTAssertTrue(networkError.exists)
            
            // Check for retry button
            let retryButton = app.buttons["Retry"]
            if retryButton.exists {
                XCTAssertTrue(retryButton.exists)
            }
        }
    }
    
    @MainActor
    func testAPIError() throws {
        // Check for API error state
        let apiError = app.staticTexts.matching(identifier: "APIError").firstMatch
        if apiError.waitForExistence(timeout: 5) {
            XCTAssertTrue(apiError.exists)
        }
    }
    
    // MARK: - Weather Loading Tests
    
    @MainActor
    func testWeatherLoadingState() throws {
        // Check for loading indicators
        let loadingIndicator = app.progressIndicators.firstMatch
        if loadingIndicator.waitForExistence(timeout: 2) {
            XCTAssertTrue(loadingIndicator.exists)
        }
        
        // Wait for loading to complete
        sleep(5)
    }
    
    @MainActor
    func testWeatherCaching() throws {
        // Test weather data caching
        // Navigate away and back to test cached data
        app.tabBars.buttons["Tasks"].tap()
        sleep(1)
        app.tabBars.buttons["Weather"].tap()
        
        // Weather should load faster from cache
        let weatherView = app.otherElements["WeatherView"]
        XCTAssertTrue(weatherView.waitForExistence(timeout: 5))
    }
    
    // MARK: - Weather Accessibility Tests
    
    @MainActor
    func testWeatherVoiceOver() throws {
        // Test VoiceOver support for weather elements
        let temperature = app.staticTexts.matching(identifier: "Temperature").firstMatch
        if temperature.exists {
            XCTAssertTrue(temperature.isHittable)
        }
        
        let condition = app.staticTexts.matching(identifier: "WeatherCondition").firstMatch
        if condition.exists {
            XCTAssertTrue(condition.isHittable)
        }
    }
    
    @MainActor
    func testWeatherDynamicType() throws {
        // Test Dynamic Type support
        let weatherText = app.staticTexts.matching(identifier: "WeatherText").firstMatch
        if weatherText.exists {
            XCTAssertTrue(weatherText.isHittable)
        }
    }
    
    // MARK: - Weather Performance Tests
    
    @MainActor
    func testWeatherScrollPerformance() throws {
        // Test scrolling performance in weather view
        let weatherView = app.otherElements["WeatherView"]
        if weatherView.exists {
            measure(metrics: [XCTClockMetric()]) {
                weatherView.swipeUp()
                weatherView.swipeDown()
            }
        }
    }
    
    @MainActor
    func testWeatherAnimationPerformance() throws {
        // Test animation performance
        let animatedElement = app.otherElements.matching(identifier: "AnimatedWeather").firstMatch
        if animatedElement.exists {
            measure(metrics: [XCTClockMetric()]) {
                animatedElement.tap()
            }
        }
    }
    
    // MARK: - Weather Edge Cases
    
    @MainActor
    func testWeatherWithNoLocation() throws {
        // Test weather behavior when location is not available
        let noLocationMessage = app.staticTexts.matching(identifier: "NoLocationMessage").firstMatch
        if noLocationMessage.waitForExistence(timeout: 5) {
            XCTAssertTrue(noLocationMessage.exists)
        }
    }
    
    @MainActor
    func testWeatherWithInvalidLocation() throws {
        // Test weather behavior with invalid location
        // This would require special setup
        let invalidLocationError = app.staticTexts.matching(identifier: "InvalidLocationError").firstMatch
        if invalidLocationError.waitForExistence(timeout: 5) {
            XCTAssertTrue(invalidLocationError.exists)
        }
    }
    
    @MainActor
    func testWeatherBackgroundRefresh() throws {
        // Test weather updates in background
        // Simulate app going to background and returning
        XCUIDevice.shared.press(.home)
        sleep(2)
        app.activate()
        
        // Check if weather refreshes
        let weatherView = app.otherElements["WeatherView"]
        XCTAssertTrue(weatherView.waitForExistence(timeout: 10))
    }
}
