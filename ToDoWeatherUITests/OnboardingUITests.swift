//
//  OnboardingUITests.swift
//  ToDoWeatherUITests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest

final class OnboardingUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        
        // Reset onboarding state before each test
        app.launchArguments = ["--reset-onboarding"]
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testOnboardingFlow() throws {
        // Verify we start on the first onboarding screen
        XCTAssertTrue(app.staticTexts["Welcome to ToDoWeather"].exists)
        XCTAssertTrue(app.staticTexts["Your Personal Assistant"].exists)
        
        // Tap "Get Started" to go to next screen
        app.buttons["Get Started"].tap()
        
        // Verify we're on the task management screen
        XCTAssertTrue(app.staticTexts["Smart Task Management"].exists)
        XCTAssertTrue(app.staticTexts["Organize Your Life"].exists)
        
        // Continue to next screen
        app.buttons["Continue"].tap()
        
        // Verify we're on the weather planning screen
        XCTAssertTrue(app.staticTexts["Weather-Aware Planning"].exists)
        XCTAssertTrue(app.staticTexts["Plan with the Weather"].exists)
        
        // Continue to location permission screen
        app.buttons["Continue"].tap()
        
        // Verify we're on the location permission screen
        XCTAssertTrue(app.staticTexts["Location Access"].exists)
        XCTAssertTrue(app.staticTexts["Personalized Experience"].exists)
        
        // Skip location permission for this test
        app.buttons["Skip for Now"].tap()
        
        // Verify we're on the final screen
        XCTAssertTrue(app.staticTexts["You're All Set!"].exists)
        XCTAssertTrue(app.staticTexts["Ready to Get Started"].exists)
        
        // Complete onboarding
        app.buttons["Start Using App"].tap()
        
        // Verify we're now in the main app (should see tab bar)
        XCTAssertTrue(app.tabBars.buttons["Tasks"].exists)
        XCTAssertTrue(app.tabBars.buttons["Weather"].exists)
        XCTAssertTrue(app.tabBars.buttons["Settings"].exists)
    }
    
    func testOnboardingLocationPermission() throws {
        // Navigate to location permission screen
        app.buttons["Get Started"].tap()
        app.buttons["Continue"].tap()
        app.buttons["Continue"].tap()
        
        // Verify location permission screen
        XCTAssertTrue(app.staticTexts["Location Access"].exists)
        
        // Test "Allow Location" button
        app.buttons["Allow Location"].tap()
        
        // Should proceed to final screen
        XCTAssertTrue(app.staticTexts["You're All Set!"].exists)
    }
    
    func testOnboardingPageIndicators() throws {
        // Verify page indicators are present
        let pageIndicators = app.otherElements.containing(.any, identifier: "pageIndicator")
        XCTAssertTrue(pageIndicators.count > 0)
        
        // Navigate through pages and verify indicators update
        app.buttons["Get Started"].tap()
        app.buttons["Continue"].tap()
        app.buttons["Continue"].tap()
        app.buttons["Skip for Now"].tap()
        
        // Should be on final page
        XCTAssertTrue(app.staticTexts["You're All Set!"].exists)
    }
    
    func testOnboardingSwipeNavigation() throws {
        // Test swiping between onboarding pages
        let firstPage = app.staticTexts["Welcome to ToDoWeather"]
        XCTAssertTrue(firstPage.exists)
        
        // Swipe left to go to next page
        firstPage.swipeLeft()
        
        // Should be on task management page
        XCTAssertTrue(app.staticTexts["Smart Task Management"].exists)
        
        // Swipe left again
        app.staticTexts["Smart Task Management"].swipeLeft()
        
        // Should be on weather planning page
        XCTAssertTrue(app.staticTexts["Weather-Aware Planning"].exists)
    }
}
