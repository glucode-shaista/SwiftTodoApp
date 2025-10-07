//
//  OnboardingManagerTests.swift
//  ToDoWeatherTests
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import XCTest
@testable import ToDoWeather

final class OnboardingManagerTests: XCTestCase {
    var onboardingManager: OnboardingManager!
    
    override func setUp() {
        super.setUp()
        // Clear UserDefaults for clean test state
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        onboardingManager = OnboardingManager()
    }
    
    override func tearDown() {
        // Clean up UserDefaults after each test
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        onboardingManager = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertFalse(onboardingManager.hasCompletedOnboarding)
        XCTAssertEqual(onboardingManager.currentPageIndex, 0)
    }
    
    func testNextPage() {
        onboardingManager.nextPage()
        XCTAssertEqual(onboardingManager.currentPageIndex, 1)
        
        onboardingManager.nextPage()
        XCTAssertEqual(onboardingManager.currentPageIndex, 2)
    }
    
    func testPreviousPage() {
        onboardingManager.currentPageIndex = 2
        onboardingManager.previousPage()
        XCTAssertEqual(onboardingManager.currentPageIndex, 1)
        
        onboardingManager.previousPage()
        XCTAssertEqual(onboardingManager.currentPageIndex, 0)
    }
    
    func testPreviousPageDoesNotGoBelowZero() {
        onboardingManager.previousPage()
        XCTAssertEqual(onboardingManager.currentPageIndex, 0)
    }
    
    func testNextPageDoesNotExceedMaxPages() {
        onboardingManager.currentPageIndex = OnboardingPage.pages.count - 1
        onboardingManager.nextPage()
        XCTAssertEqual(onboardingManager.currentPageIndex, OnboardingPage.pages.count - 1)
    }
    
    func testCompleteOnboarding() {
        onboardingManager.completeOnboarding()
        XCTAssertTrue(onboardingManager.hasCompletedOnboarding)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: "hasCompletedOnboarding"))
    }
    
    func testResetOnboarding() {
        // First complete onboarding
        onboardingManager.completeOnboarding()
        onboardingManager.currentPageIndex = 3
        
        // Then reset
        onboardingManager.resetOnboarding()
        
        XCTAssertFalse(onboardingManager.hasCompletedOnboarding)
        XCTAssertEqual(onboardingManager.currentPageIndex, 0)
        XCTAssertFalse(UserDefaults.standard.bool(forKey: "hasCompletedOnboarding"))
    }
    
    func testSkipToEnd() {
        onboardingManager.skipToEnd()
        XCTAssertEqual(onboardingManager.currentPageIndex, OnboardingPage.pages.count - 1)
    }
    
    func testOnboardingPagesCount() {
        XCTAssertEqual(OnboardingPage.pages.count, 5)
    }
    
    func testOnboardingPagesStructure() {
        let pages = OnboardingPage.pages
        
        // Test first page
        XCTAssertEqual(pages[0].title, "Welcome to ToDoWeather")
        XCTAssertEqual(pages[0].id, 0)
        XCTAssertFalse(pages[0].isLastPage)
        
        // Test last page
        let lastPage = pages.last!
        XCTAssertEqual(lastPage.title, "You're All Set!")
        XCTAssertTrue(lastPage.isLastPage)
        XCTAssertEqual(lastPage.id, 4)
    }
}
