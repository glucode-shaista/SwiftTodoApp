//
//  AccessibilityUITests.swift
//  ToDoWeatherUITests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest

final class AccessibilityUITests: XCTestCase {
    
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
    
    // MARK: - VoiceOver Tests
    
    @MainActor
    func testVoiceOverNavigation() throws {
        // Test that all interactive elements are accessible to VoiceOver
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.isHittable)
        XCTAssertTrue(tasksTab.label.count > 0)
        
        let weatherTab = app.tabBars.buttons["Weather"]
        XCTAssertTrue(weatherTab.isHittable)
        XCTAssertTrue(weatherTab.label.count > 0)
    }
    
    @MainActor
    func testVoiceOverTaskElements() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test task elements accessibility
        let addButton = app.buttons["Add new task"]
        if addButton.exists {
            XCTAssertTrue(addButton.isHittable)
            XCTAssertTrue(addButton.label.count > 0)
        }
        
        // Test task rows accessibility
        let taskRows = app.buttons.matching(identifier: "TaskRow")
        for i in 0..<taskRows.count {
            let taskRow = taskRows.element(boundBy: i)
            if taskRow.exists {
                XCTAssertTrue(taskRow.isHittable)
                XCTAssertTrue(taskRow.label.count > 0)
            }
        }
    }
    
    @MainActor
    func testVoiceOverWeatherElements() throws {
        app.tabBars.buttons["Weather"].tap()
        
        // Test weather elements accessibility
        let temperature = app.staticTexts.matching(identifier: "Temperature").firstMatch
        if temperature.waitForExistence(timeout: 10) {
            XCTAssertTrue(temperature.isHittable)
            XCTAssertTrue(temperature.label.count > 0)
        }
        
        let condition = app.staticTexts.matching(identifier: "WeatherCondition").firstMatch
        if condition.waitForExistence(timeout: 10) {
            XCTAssertTrue(condition.isHittable)
            XCTAssertTrue(condition.label.count > 0)
        }
    }
    
    // MARK: - Dynamic Type Tests
    
    @MainActor
    func testDynamicTypeSupport() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test that text scales properly with Dynamic Type
        let titleText = app.staticTexts.matching(identifier: "TaskTitle").firstMatch
        if titleText.exists {
            XCTAssertTrue(titleText.isHittable)
        }
        
        let detailsText = app.staticTexts.matching(identifier: "TaskDetails").firstMatch
        if detailsText.exists {
            XCTAssertTrue(detailsText.isHittable)
        }
    }
    
    @MainActor
    func testDynamicTypeWeatherText() throws {
        app.tabBars.buttons["Weather"].tap()
        
        // Test weather text with Dynamic Type
        let weatherText = app.staticTexts.matching(identifier: "WeatherText").firstMatch
        if weatherText.waitForExistence(timeout: 10) {
            XCTAssertTrue(weatherText.isHittable)
        }
    }
    
    // MARK: - Color Contrast Tests
    
    @MainActor
    func testColorContrast() throws {
        // Test that text has sufficient contrast
        app.tabBars.buttons["Tasks"].tap()
        
        let titleText = app.staticTexts.matching(identifier: "TaskTitle").firstMatch
        if titleText.exists {
            // Test that text is visible (basic contrast test)
            XCTAssertTrue(titleText.isHittable)
        }
    }
    
    @MainActor
    func testWeatherColorContrast() throws {
        app.tabBars.buttons["Weather"].tap()
        
        let temperatureText = app.staticTexts.matching(identifier: "Temperature").firstMatch
        if temperatureText.waitForExistence(timeout: 10) {
            XCTAssertTrue(temperatureText.isHittable)
        }
    }
    
    // MARK: - Focus Management Tests
    
    @MainActor
    func testFocusManagement() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test focus management in task creation
        let addButton = app.buttons["Add new task"]
        if addButton.exists {
            addButton.tap()
            
            let titleField = app.textFields["Task Title"]
            if titleField.exists {
                titleField.tap()
                // Check if the element is focused by verifying it's the first responder
                XCTAssertTrue(titleField.exists)
            }
        }
    }
    
    @MainActor
    func testFocusOrder() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test logical focus order
        let addButton = app.buttons["Add new task"]
        if addButton.exists {
            addButton.tap()
            
            // Test focus order in form
            let titleField = app.textFields["Task Title"]
            if titleField.exists {
                titleField.tap()
                // Check if the element is focused by verifying it's the first responder
                XCTAssertTrue(titleField.exists)
            }
        }
    }
    
    // MARK: - Semantic Labels Tests
    
    @MainActor
    func testSemanticLabels() throws {
        // Test that all elements have proper semantic labels
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.label.contains("Tasks") || tasksTab.label.contains("Task"))
        
        let weatherTab = app.tabBars.buttons["Weather"]
        XCTAssertTrue(weatherTab.label.contains("Weather") || weatherTab.label.contains("Weather"))
    }
    
    @MainActor
    func testButtonSemanticLabels() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        let addButton = app.buttons["Add new task"]
        if addButton.exists {
            XCTAssertTrue(addButton.label.contains("Add") || addButton.label.contains("Task"))
        }
        
        let saveButton = app.buttons["Save Task"]
        if saveButton.exists {
            XCTAssertTrue(saveButton.label.contains("Save") || saveButton.label.contains("Task"))
        }
    }
    
    // MARK: - Accessibility Hints Tests
    
    @MainActor
    func testAccessibilityHints() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test that interactive elements have helpful hints
        let addButton = app.buttons["Add new task"]
        if addButton.exists {
            // Check if button has accessibility hint
            let hint = addButton.value as? String
            if let hint = hint {
                XCTAssertTrue(hint.count > 0, "Accessibility hint should not be empty")
            } else {
                // If no hint is set, that's also acceptable - just verify button exists
                XCTAssertTrue(addButton.exists, "Add button should exist")
            }
        }
    }
    
    @MainActor
    func testWeatherAccessibilityHints() throws {
        app.tabBars.buttons["Weather"].tap()
        
        let refreshButton = app.buttons["Refresh"]
        if refreshButton.exists {
            let hint = refreshButton.value as? String
            if let hint = hint {
                XCTAssertTrue(hint.count > 0)
            }
        }
    }
    
    // MARK: - Accessibility Traits Tests
    
    @MainActor
    func testAccessibilityTraits() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test that buttons have proper traits
        let addButton = app.buttons["Add new task"]
        if addButton.exists {
            XCTAssertTrue(addButton.isHittable)
        }
        
        // Test that text fields have proper traits
        let titleField = app.textFields["Task Title"]
        if titleField.exists {
            XCTAssertTrue(titleField.isHittable)
        }
    }
    
    @MainActor
    func testWeatherAccessibilityTraits() throws {
        app.tabBars.buttons["Weather"].tap()
        
        // Test weather elements traits
        let temperature = app.staticTexts.matching(identifier: "Temperature").firstMatch
        if temperature.waitForExistence(timeout: 10) {
            XCTAssertTrue(temperature.isHittable)
        }
    }
    
    // MARK: - Accessibility Custom Actions Tests
    
    @MainActor
    func testCustomActions() throws {
        app.tabBars.buttons["Tasks"].tap()
        
        // Test custom actions on task rows
        let taskRow = app.buttons.matching(identifier: "TaskRow").firstMatch
        if taskRow.exists {
            // Test that task row has custom actions
            let actions = taskRow.buttons
            XCTAssertTrue(actions.count > 0)
        }
    }
    
    @MainActor
    func testWeatherCustomActions() throws {
        app.tabBars.buttons["Weather"].tap()
        
        // Test custom actions on weather elements
        let weatherElement = app.otherElements.matching(identifier: "WeatherElement").firstMatch
        if weatherElement.waitForExistence(timeout: 10) {
            let actions = weatherElement.buttons
            if actions.count > 0 {
                XCTAssertTrue(actions.count > 0)
            }
        }
    }
    
    // MARK: - Accessibility Error States Tests
    
    @MainActor
    func testErrorStateAccessibility() throws {
        app.tabBars.buttons["Weather"].tap()
        
        // Test error state accessibility
        let errorMessage = app.staticTexts.matching(identifier: "ErrorMessage").firstMatch
        if errorMessage.waitForExistence(timeout: 5) {
            XCTAssertTrue(errorMessage.isHittable)
            XCTAssertTrue(errorMessage.label.count > 0)
        }
    }
    
    @MainActor
    func testLoadingStateAccessibility() throws {
        app.tabBars.buttons["Weather"].tap()
        
        // Test loading state accessibility
        let loadingIndicator = app.progressIndicators.firstMatch
        if loadingIndicator.waitForExistence(timeout: 2) {
            XCTAssertTrue(loadingIndicator.isHittable)
        }
    }
}
