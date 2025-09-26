//
//  TaskItemTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
import SwiftData
@testable import ToDoWeather

final class TaskItemTests: XCTestCase {
    
    func testTaskItemInitialization() {
        let task = TaskItem(
            title: "Test Task",
            details: "Test Details",
            isCompleted: false,
            category: .personal,
            dueDate: Date()
        )
        
        XCTAssertEqual(task.title, "Test Task")
        XCTAssertEqual(task.details, "Test Details")
        XCTAssertFalse(task.isCompleted)
        XCTAssertEqual(task.category, .personal)
        XCTAssertNotNil(task.dueDate)
        XCTAssertNotNil(task.createdAt)
    }
    
    func testTaskItemDefaultValues() {
        let task = TaskItem(title: "Simple Task")
        
        XCTAssertEqual(task.title, "Simple Task")
        XCTAssertNil(task.details)
        XCTAssertFalse(task.isCompleted)
        XCTAssertEqual(task.category, .personal)
        XCTAssertNil(task.dueDate)
        XCTAssertNotNil(task.createdAt)
    }
    
    func testTaskItemCategoryMapping() {
        let personalTask = TaskItem(title: "Personal", category: .personal)
        let workTask = TaskItem(title: "Work", category: .work)
        let shoppingTask = TaskItem(title: "Shopping", category: .shopping)
        let healthTask = TaskItem(title: "Health", category: .health)
        
        XCTAssertEqual(personalTask.category, .personal)
        XCTAssertEqual(workTask.category, .work)
        XCTAssertEqual(shoppingTask.category, .shopping)
        XCTAssertEqual(healthTask.category, .health)
    }
    
    func testTaskItemCompletionToggle() {
        let task = TaskItem(title: "Toggle Test")
        
        XCTAssertFalse(task.isCompleted)
        
        // Simulate toggle
        task.isCompleted = true
        XCTAssertTrue(task.isCompleted)
        
        task.isCompleted = false
        XCTAssertFalse(task.isCompleted)
    }
    
    func testTaskItemDueDateHandling() {
        let futureDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        let taskWithDueDate = TaskItem(title: "Due Task", dueDate: futureDate)
        let taskWithoutDueDate = TaskItem(title: "No Due Task")
        
        XCTAssertEqual(taskWithDueDate.dueDate, futureDate)
        XCTAssertNil(taskWithoutDueDate.dueDate)
    }
    
    func testTaskItemIdentifiable() {
        let task1 = TaskItem(title: "Task 1")
        let task2 = TaskItem(title: "Task 2")
        
        XCTAssertNotEqual(task1.id, task2.id)
        XCTAssertTrue(task1.id is UUID)
        XCTAssertTrue(task2.id is UUID)
    }
    
    func testTaskItemObservableObject() {
        let task = TaskItem(title: "Observable Test")
        
        // Test that TaskItem conforms to ObservableObject
        XCTAssertTrue(task is ObservableObject)
    }
}
