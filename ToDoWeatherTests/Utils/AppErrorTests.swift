//
//  AppErrorTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
@testable import ToDoWeather

final class AppErrorTests: XCTestCase {
    
    func testWeatherErrors() {
        let weatherUnavailable = AppError.weatherServiceUnavailable
        let weatherDataInvalid = AppError.weatherDataInvalid
        let weatherLocationUnavailable = AppError.weatherLocationUnavailable
        let weatherAPILimitExceeded = AppError.weatherAPILimitExceeded
        
        XCTAssert(weatherUnavailable != weatherDataInvalid)
        XCTAssert(weatherDataInvalid != weatherLocationUnavailable)
        XCTAssert(weatherLocationUnavailable != weatherAPILimitExceeded)
    }
    
    func testLocationErrors() {
        let permissionDenied = AppError.locationPermissionDenied
        let serviceDisabled = AppError.locationServiceDisabled
        let timeout = AppError.locationTimeout
        let unavailable = AppError.locationUnavailable
        
        XCTAssert(permissionDenied != serviceDisabled)
        XCTAssert(serviceDisabled != timeout)
        XCTAssert(timeout != unavailable)
    }
    
    func testDataErrors() {
        let saveFailed = AppError.dataSaveFailed
        let loadFailed = AppError.dataLoadFailed
        let corrupted = AppError.dataCorrupted
        
        XCTAssert(saveFailed != loadFailed)
        XCTAssert(loadFailed != corrupted)
    }
    
    func testConfigurationErrors() {
        let missing = AppError.configurationMissing
        let invalid = AppError.configurationInvalid
        
        XCTAssert(missing != invalid)
    }
    
    func testNetworkErrors() {
        let unavailable = AppError.networkUnavailable
        let timeout = AppError.networkTimeout
        let connectionFailed = AppError.networkConnectionFailed
        
        XCTAssert(unavailable != timeout)
        XCTAssert(timeout != connectionFailed)
    }
    
    func testAppErrorLocalizedDescription() {
        let error = AppError.weatherServiceUnavailable
        let description = error.localizedDescription
        
        XCTAssert(description.count > 0)
        XCTAssert(description.contains("weather") || description.contains("Weather"))
    }
    
    func testAppErrorRecoverySuggestion() {
        let error = AppError.locationPermissionDenied
        let suggestion = error.recoverySuggestion
        
        XCTAssert(suggestion != nil)
        XCTAssert(suggestion!.count > 0)
    }
    
    func testAppErrorIsRetryable() {
        let retryableError = AppError.weatherServiceUnavailable
        let nonRetryableError = AppError.configurationInvalid
        
        XCTAssert(retryableError.isRetryable == true)
        XCTAssert(nonRetryableError.isRetryable == false)
    }
    
    func testAppErrorEquatable() {
        let error1 = AppError.weatherServiceUnavailable
        let error2 = AppError.weatherServiceUnavailable
        let error3 = AppError.weatherDataInvalid
        
        XCTAssert(error1 == error2)
        XCTAssert(error1 != error3)
    }
    
    func testAppErrorLocalizedError() {
        let error = AppError.weatherServiceUnavailable
        
        XCTAssertTrue(error is LocalizedError, "AppError should conform to LocalizedError")
        XCTAssertNotNil(error.errorDescription, "Error should have a description")
        XCTAssertNotNil(error.recoverySuggestion, "Error should have a recovery suggestion")
        
        // Verify the actual content
        XCTAssertFalse(error.errorDescription?.isEmpty ?? true, "Error description should not be empty")
        XCTAssertFalse(error.recoverySuggestion?.isEmpty ?? true, "Recovery suggestion should not be empty")
        
        // failureReason is not implemented in AppError, so we don't test it
        // XCTAssert(error.failureReason != nil) // Not implemented
    }
}
