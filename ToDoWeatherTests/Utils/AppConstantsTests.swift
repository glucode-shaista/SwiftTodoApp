//
//  AppConstantsTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
@testable import ToDoWeather

final class AppConstantsTests: XCTestCase {
    
    func testAppConstantsUIValues() {
        XCTAssert(AppConstants.UI.defaultItemsPerPage > 0)
        XCTAssert(AppConstants.UI.defaultSpacing > 0)
        XCTAssert(AppConstants.UI.weatherIconSize > 0)
        XCTAssert(AppConstants.UI.shortAnimationDuration > 0)
    }
    
    func testAppConstantsNetworkValues() {
        XCTAssert(AppConstants.Network.requestTimeout > 0)
        XCTAssert(AppConstants.Network.resourceTimeout > 0)
        XCTAssert(AppConstants.Network.keyRotationInterval > 0)
        XCTAssert(AppConstants.Network.keyExpirationWarningDays > 0)
    }
    
    func testAppConstantsLocationValues() {
        XCTAssert(AppConstants.Location.debounceInterval > 0)
        XCTAssert(AppConstants.Location.minimumDistanceChange > 0)
        XCTAssert(AppConstants.Location.locationRequestTimeout > 0)
    }
    
    func testAppConstantsValidationValues() {
        XCTAssert(AppConstants.Validation.maxTaskTitleLength > 0)
        XCTAssert(AppConstants.Validation.maxTaskDetailsLength > 0)
        XCTAssert(AppConstants.Validation.titleRequired.count > 0)
    }
    
    
    func testAppConstantsErrorMessages() {
        let networkError = AppConstants.ErrorMessages.networkUnavailable
        let locationError = AppConstants.ErrorMessages.locationPermissionDenied
        
        XCTAssert(networkError.count > 0)
        XCTAssert(locationError.count > 0)
        XCTAssert(networkError != locationError)
    }
    
    func testAppConstantsLoggingValues() {
        XCTAssert(AppConstants.Logging.subsystem.count > 0)
        XCTAssert(AppConstants.Logging.subsystem.contains("todoweather"))
    }
    
    func testAppConstantsTextValues() {
        XCTAssert(AppConstants.Text.tasksTitle.count > 0)
        XCTAssert(AppConstants.Text.weatherTitle.count > 0)
        XCTAssert(AppConstants.Text.addTaskTitle.count > 0)
    }
    
    func testAppConstantsDateFormattingValues() {
        XCTAssert(AppConstants.DateFormatting.weekdayFormat.count > 0)
        XCTAssert(AppConstants.DateFormatting.weekdayFormatFull.count > 0)
        XCTAssert(AppConstants.DateFormatting.dateFormat.count > 0)
    }
}
