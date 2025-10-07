//
//  OnboardingManager.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import Foundation
import SwiftUI

@MainActor
class OnboardingManager: ObservableObject {
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }
    
    @Published var currentPageIndex: Int = 0
    @Published var shouldRequestLocation: Bool = false
    
    private let locationManager: LocationManager
    
    init(locationManager: LocationManager = LocationManager()) {
        self.locationManager = locationManager
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
    
    func nextPage() {
        if currentPageIndex < OnboardingPage.pages.count - 1 {
            currentPageIndex += 1
        }
    }
    
    func previousPage() {
        if currentPageIndex > 0 {
            currentPageIndex -= 1
        }
    }
    
    func skipToEnd() {
        currentPageIndex = OnboardingPage.pages.count - 1
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        Logger.info("Onboarding completed", category: .ui)
    }
    
    func requestLocationPermission() {
        shouldRequestLocation = true
        Logger.info("Requesting location permission", category: .ui)
        
        // Request location which will trigger permission request if needed
        locationManager.requestLocation()
        
        // Set up a timer to check permission status and continue after a delay
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
            
            shouldRequestLocation = false
            
            // Check the current authorization status
            let status = locationManager.authorizationStatus
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                Logger.info("Location permission granted", category: .ui)
            } else {
                Logger.info("Location permission denied or not determined", category: .ui)
            }
            
            // Continue to next page regardless of permission result
            nextPage()
        }
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
        currentPageIndex = 0
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        Logger.info("Onboarding reset", category: .ui)
    }
}
