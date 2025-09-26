//
//  LoggerTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
import os.log
@testable import ToDoWeather

final class LoggerTests: XCTestCase {
    
    func testLoggerCategories() {
        XCTAssert(Logger.weather != nil)
        XCTAssert(Logger.location != nil)
        XCTAssert(Logger.data != nil)
        XCTAssert(Logger.network != nil)
        XCTAssert(Logger.ui != nil)
        XCTAssert(Logger.error != nil)
    }
    
    func testLoggerDebugMethod() {
        // Test that debug method exists and can be called
        Logger.debug("Test debug message", category: .general)
        XCTAssert(true) // If we get here without crashing, the method works
    }
    
    func testLoggerInfoMethod() {
        // Test that info method exists and can be called
        Logger.info("Test info message", category: .general)
        XCTAssert(true) // If we get here without crashing, the method works
    }
    
    func testLoggerWarningMethod() {
        // Test that warning method exists and can be called
        Logger.warning("Test warning message", category: .general)
        XCTAssert(true) // If we get here without crashing, the method works
    }
    
    func testLoggerErrorMethod() {
        // Test that error method exists and can be called
        Logger.error("Test error message", category: .general)
        XCTAssert(true) // If we get here without crashing, the method works
    }
    
    func testLoggerWithDifferentCategories() {
        Logger.debug("Weather debug", category: .weather)
        Logger.info("Location info", category: .location)
        Logger.warning("Data warning", category: .data)
        Logger.error("Network error", category: .network)
        Logger.error("UI error", category: .ui)
        
        XCTAssert(true) // If we get here without crashing, all categories work
    }
    
    func testLoggerWithFileAndFunction() {
        Logger.debug("Test with file info", category: .general, file: #file, function: #function, line: #line)
        XCTAssert(true) // If we get here without crashing, the method works with file info
    }
    
    func testLoggerPerformance() {
        let startTime = Date()
        
        // Log multiple messages to test performance
        for i in 0..<100 {
            Logger.debug("Performance test message \(i)", category: .general)
        }
        
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        XCTAssert(duration < 1.0) // Should complete in less than 1 second
    }
}
