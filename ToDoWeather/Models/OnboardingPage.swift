//
//  OnboardingPage.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI

struct OnboardingPage {
    let id: Int
    let title: String
    let subtitle: String
    let description: String
    let imageName: String
    let primaryButtonTitle: String
    let secondaryButtonTitle: String?
    let isLastPage: Bool
    
    static let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            title: "Welcome to ToDoWeather",
            subtitle: "Your Personal Assistant",
            description: "Stay organized with smart task management and weather-aware planning. Get things done while staying prepared for any weather condition.",
            imageName: "sun.max.fill",
            primaryButtonTitle: "Get Started",
            secondaryButtonTitle: nil,
            isLastPage: false
        ),
        OnboardingPage(
            id: 1,
            title: "Smart Task Management",
            subtitle: "Organize Your Life",
            description: "Create, categorize, and track your tasks with ease. Set priorities, add due dates, and never miss an important deadline again.",
            imageName: "checkmark.square.fill",
            primaryButtonTitle: "Continue",
            secondaryButtonTitle: nil,
            isLastPage: false
        ),
        OnboardingPage(
            id: 2,
            title: "Weather-Aware Planning",
            subtitle: "Plan with the Weather",
            description: "Get personalized task suggestions based on current weather conditions. Perfect for planning outdoor activities or indoor tasks.",
            imageName: "cloud.sun.fill",
            primaryButtonTitle: "Continue",
            secondaryButtonTitle: nil,
            isLastPage: false
        ),
        OnboardingPage(
            id: 3,
            title: "Location Access",
            subtitle: "Personalized Experience",
            description: "Allow location access to get accurate weather information and receive location-based task suggestions tailored to your area.",
            imageName: "location.fill",
            primaryButtonTitle: "Allow Location",
            secondaryButtonTitle: "Skip for Now",
            isLastPage: false
        ),
        OnboardingPage(
            id: 4,
            title: "You're All Set!",
            subtitle: "Ready to Get Started",
            description: "Start managing your tasks and planning your day with weather insights. Your productivity journey begins now!",
            imageName: "star.fill",
            primaryButtonTitle: "Start Using App",
            secondaryButtonTitle: nil,
            isLastPage: true
        )
    ]
}
