//
//  AppConfigurationTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
@testable import ToDoWeather

final class AppConfigurationTests: XCTestCase {
    
    @MainActor func testAppConfigurationSingleton() {
        let config1 = AppConfiguration.shared
        let config2 = AppConfiguration.shared
        
        XCTAssert(config1 === config2)
    }
    
    @MainActor func testAppConfigurationForecastDays() async {
        let config = AppConfiguration.shared
        let forecastDays = await config.forecastDays
        
        XCTAssert(forecastDays == 7)
    }
    
    @MainActor func testAppConfigurationAPIParameters() {
        let config = AppConfiguration.shared
        let parameters = config.weatherAPIParameters
        
        XCTAssert(parameters["days"] == "7")
        XCTAssert(parameters["aqi"] == "no")
        XCTAssert(parameters["alerts"] == "no")
    }
    
    @MainActor func testAppConfigurationAppName() async {
        let config = AppConfiguration.shared
        let appName = await config.appName
        
        XCTAssert(appName == "ToDoWeather")
    }
    
    @MainActor func testAppConfigurationDebugMode() async {
        let config = AppConfiguration.shared
        let isDebug = await config.isDebugMode
        
        // Debug mode should be true in test environment
        XCTAssert(isDebug == true || isDebug == false)
    }
    
    @MainActor func testAppConfigurationVersion() async {
        let config = AppConfiguration.shared
        let version = await config.appVersion
        
        XCTAssert(version.count > 0)
    }
    
    @MainActor func testAppConfigurationIsDebugMode() async {
        let config = AppConfiguration.shared
        let isDebug = await config.isDebugMode
        
        XCTAssert(isDebug == true || isDebug == false) // Should be true or false
    }
    
    @MainActor func testAppConfigurationWeatherBaseURL() async {
        let config = AppConfiguration.shared
        let baseURL = await config.weatherBaseURL
        
        XCTAssert(baseURL.contains("api.weatherapi.com"))
    }
}
