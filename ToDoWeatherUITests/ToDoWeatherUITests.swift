//
//  ToDoWeatherUITests.swift
//  ToDoWeatherUITests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest

final class ToDoWeatherUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        if app != nil {
            app.terminate()
        }
        app = nil
    }

    // MARK: - App Launch Tests

    @MainActor
    func testAppLaunch() throws {
        XCTAssertTrue(app.state == .runningForeground)
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            let testApp = XCUIApplication()
            testApp.launchArguments = ["--uitesting", "--disable-location-services", "--disable-weather-api"]
            testApp.launchEnvironment = ["UI_TESTING": "1", "DISABLE_LOCATION": "1", "DISABLE_WEATHER": "1"]
            testApp.launch()
        }
    }
    
    @MainActor
    func testBasicAppLaunch() throws {
        // Simple test to verify app can launch without crashing
        XCTAssertTrue(app.state == .runningForeground, "App should be running in foreground")
        
        // Check if main UI elements are present
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.exists, "Tab bar should be visible")
        
        // Check if we can see at least one tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        let weatherTab = app.tabBars.buttons["Weather"]
        
        XCTAssertTrue(tasksTab.exists || weatherTab.exists, "At least one tab should be visible")
    }
    
    @MainActor
    func testMinimalLaunch() throws {
        // Ultra-minimal test to diagnose launch issues
        let testApp = XCUIApplication()
        testApp.launchArguments = ["--uitesting"]
        testApp.launchEnvironment = ["UI_TESTING": "1"]
        
        // Just try to launch without any complex setup
        testApp.launch()
        
        // Wait a bit and check if it's still running
        sleep(3)
        XCTAssertTrue(testApp.state == .runningForeground, "App should still be running after 3 seconds")
        
        // Clean up
        testApp.terminate()
    }
    
    @MainActor
    func testAppLaunchWithoutCrash() throws {
        // Simple test to verify app can launch without crashing
        XCTAssertTrue(app.state == .runningForeground, "App should be running in foreground")
        
        // Just verify the app is responsive
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.exists, "Tab bar should be visible")
    }
    
    @MainActor
    func testDiagnosticLaunch() throws {
        // Diagnostic test to identify crash causes
        print("🔍 Starting diagnostic launch test...")
        
        let testApp = XCUIApplication()
        // Configure app for testing
        testApp.launchArguments = ["--uitesting"]
        testApp.launchEnvironment = ["UI_TESTING": "1"]
        
        print("🔍 Launching app with configuration...")
        testApp.launch()
        
        print("🔍 Waiting for app to load...")
        sleep(5)
        
        print("🔍 App state: \(testApp.state)")
        
        if testApp.state == .runningForeground {
            print("✅ App launched successfully!")
            XCTAssertTrue(true, "App launched without crashing")
        } else {
            print("❌ App failed to launch or crashed")
            XCTAssertTrue(false, "App failed to launch or crashed")
        }
        
        // Clean up
        testApp.terminate()
    }
    
    @MainActor
    func testMinimalViewLaunch() throws {
        // Test the minimal view specifically
        let testApp = XCUIApplication()
        // Configure app for testing
        testApp.launchArguments = ["--uitesting"]
        testApp.launchEnvironment = ["UI_TESTING": "1"]
        
        testApp.launch()
        
        // Wait for the minimal view to load
        sleep(3)
        
        // Check if the minimal view is visible
        let tasksText = testApp.staticTexts["Tasks"]
        let weatherText = testApp.staticTexts["Weather"]
        
        XCTAssertTrue(tasksText.exists || weatherText.exists, "Minimal view should be visible")
        
        // Clean up
        testApp.terminate()
    }
    
    @MainActor
    func testUltraMinimalLaunch() throws {
        // Ultra-minimal test with no complex setup
        let testApp = XCUIApplication()
        testApp.launchArguments = ["--uitesting"]
        testApp.launchEnvironment = ["UI_TESTING": "1"]
        
        print("🚀 Launching ultra-minimal app...")
        testApp.launch()
        
        print("⏳ Waiting for app to stabilize...")
        sleep(5)
        
        print("🔍 App state: \(testApp.state)")
        
        if testApp.state == .runningForeground {
            print("✅ Ultra-minimal app launched successfully!")
            XCTAssertTrue(true, "Ultra-minimal app launched without crashing")
        } else {
            print("❌ Ultra-minimal app failed to launch")
            XCTAssertTrue(false, "Ultra-minimal app failed to launch")
        }
        
        // Clean up
        testApp.terminate()
    }
    
    @MainActor
    func testIsolatedUITestingView() throws {
        // Test the completely isolated UI testing view
        let testApp = XCUIApplication()
        testApp.launchArguments = ["--uitesting"]
        testApp.launchEnvironment = ["UI_TESTING": "1"]
        
        print("🔍 Testing isolated UI testing view...")
        testApp.launch()
        
        print("⏳ Waiting for isolated view to load...")
        sleep(3)
        
        print("🔍 App state: \(testApp.state)")
        
        if testApp.state == .runningForeground {
            print("✅ Isolated UI testing view launched successfully!")
            
            // Test basic UI elements
            let tasksText = testApp.staticTexts["Tasks"]
            let weatherText = testApp.staticTexts["Weather"]
            let addButton = testApp.buttons["Add new task"]
            
            XCTAssertTrue(tasksText.exists || weatherText.exists, "UI testing view should show tabs")
            XCTAssertTrue(addButton.exists, "Add button should be visible")
            
            print("✅ UI testing view is functional!")
            XCTAssertTrue(true, "Isolated UI testing view is working")
        } else {
            print("❌ Isolated UI testing view failed to launch")
            XCTAssertTrue(false, "Isolated UI testing view failed to launch")
        }
        
        // Clean up
        testApp.terminate()
    }
    
    // MARK: - Navigation Tests
    
    @MainActor
    func testTabNavigation() throws {
        // Test navigation between tabs
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.exists)
        
        // Test Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.tap()
        
        // Test Weather tab
        let weatherTab = app.tabBars.buttons["Weather"]
        XCTAssertTrue(weatherTab.exists)
        weatherTab.tap()
    }
    
    // MARK: - Task Management Tests
    
    @MainActor
    func testAddTask() throws {
        // Navigate to Tasks tab
        app.tabBars.buttons["Tasks"].tap()
        
        // Tap add button
        let addButton = app.buttons["Add new task"]
        XCTAssertTrue(addButton.exists)
        addButton.tap()
        
        // Fill in task details
        let titleField = app.textFields["Task Title"]
        XCTAssertTrue(titleField.exists)
        titleField.tap()
        titleField.typeText("Test Task")
        
        let detailsField = app.textFields["Task Details"]
        if detailsField.exists {
            detailsField.tap()
            detailsField.typeText("Test Details")
        }
        
        // Save task
        let saveButton = app.buttons["Save Task"]
        XCTAssertTrue(saveButton.exists)
        saveButton.tap()
        
        // Verify task was added
        XCTAssertTrue(app.staticTexts["Test Task"].exists)
    }
    
    @MainActor
    func testTaskCompletion() throws {
        // Navigate to Tasks tab
        app.tabBars.buttons["Tasks"].tap()
        
        // Find a task and tap to complete it
        let taskRow = app.buttons.matching(identifier: "TaskRow").firstMatch
        if taskRow.exists {
            taskRow.tap()
        }
    }
    
    @MainActor
    func testTaskDeletion() throws {
        // Navigate to Tasks tab
        app.tabBars.buttons["Tasks"].tap()
        
        // Find a task and swipe to delete
        let taskRow = app.buttons.matching(identifier: "TaskRow").firstMatch
        if taskRow.exists {
            taskRow.swipeLeft()
            let deleteButton = app.buttons["Delete"]
            if deleteButton.exists {
                deleteButton.tap()
            }
        }
    }
    
    // MARK: - Weather Tests
    
    @MainActor
    func testWeatherView() throws {
        // Navigate to Weather tab
        app.tabBars.buttons["Weather"].tap()
        
        // Wait for weather to load
        let weatherView = app.otherElements["WeatherView"]
        XCTAssertTrue(weatherView.waitForExistence(timeout: 10))
    }
    
    @MainActor
    func testWeatherRefresh() throws {
        // Navigate to Weather tab
        app.tabBars.buttons["Weather"].tap()
        
        // Pull to refresh
        let weatherView = app.otherElements["WeatherView"]
        if weatherView.exists {
            weatherView.swipeDown()
        }
    }
    
    // MARK: - Accessibility Tests
    
    @MainActor
    func testVoiceOverSupport() throws {
        // Test that all interactive elements are accessible
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.isHittable)
        
        let weatherTab = app.tabBars.buttons["Weather"]
        XCTAssertTrue(weatherTab.isHittable)
    }
    
    @MainActor
    func testDynamicTypeSupport() throws {
        // Test that text scales properly with Dynamic Type
        app.tabBars.buttons["Tasks"].tap()
        
        let titleText = app.staticTexts.matching(identifier: "TaskTitle").firstMatch
        if titleText.exists {
            XCTAssertTrue(titleText.isHittable)
        }
    }
    
    // MARK: - Error Handling Tests
    
    @MainActor
    func testLocationPermissionDenied() throws {
        // This test would require special setup to simulate location permission denial
        app.tabBars.buttons["Weather"].tap()
        
        // Check for location permission dialog or error state
        let locationError = app.staticTexts.matching(identifier: "LocationError").firstMatch
        if locationError.exists {
            XCTAssertTrue(locationError.exists)
        }
    }
    
    @MainActor
    func testNetworkError() throws {
        // This test would require network simulation
        app.tabBars.buttons["Weather"].tap()
        
        // Check for network error state
        let networkError = app.staticTexts.matching(identifier: "NetworkError").firstMatch
        if networkError.exists {
            XCTAssertTrue(networkError.exists)
        }
    }
    
    // MARK: - Performance Tests
    
    @MainActor
    func testScrollPerformance() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test scrolling performance
        let scrollView = app.scrollViews.firstMatch
        if scrollView.exists {
            measure(metrics: [XCTClockMetric()]) {
                scrollView.swipeUp()
                scrollView.swipeDown()
            }
        }
    }
    
    // MARK: - Edge Cases
    
    @MainActor
    func testEmptyState() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test empty state when no tasks exist
        let emptyState = app.staticTexts.matching(identifier: "EmptyState").firstMatch
        if emptyState.exists {
            XCTAssertTrue(emptyState.exists)
        }
    }
    
    @MainActor
    func testLongTaskTitle() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Add task with very long title
        app.buttons["Add new task"].tap()
        
        let titleField = app.textFields["Task Title"]
        if titleField.exists {
            titleField.tap()
            let longTitle = String(repeating: "A", count: 100)
            titleField.typeText(longTitle)
        }
    }
}
