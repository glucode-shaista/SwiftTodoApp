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
            title: String(localized: "welcome_to_todoweather"),
            subtitle: String(localized: "your_personal_assistant"),
            description: String(localized: "welcome_description"),
            imageName: "sun.max.fill",
            primaryButtonTitle: String(localized: "get_started"),
            secondaryButtonTitle: nil,
            isLastPage: false
        ),
        OnboardingPage(
            id: 1,
            title: String(localized: "smart_task_management"),
            subtitle: String(localized: "organize_your_life"),
            description: String(localized: "task_management_description"),
            imageName: "checkmark.square.fill",
            primaryButtonTitle: String(localized: "continue"),
            secondaryButtonTitle: nil,
            isLastPage: false
        ),
        OnboardingPage(
            id: 2,
            title: String(localized: "weather_aware_planning"),
            subtitle: String(localized: "plan_with_weather"),
            description: String(localized: "weather_planning_description"),
            imageName: "cloud.sun.fill",
            primaryButtonTitle: String(localized: "continue"),
            secondaryButtonTitle: nil,
            isLastPage: false
        ),
        OnboardingPage(
            id: 3,
            title: String(localized: "location_access"),
            subtitle: String(localized: "personalized_experience"),
            description: String(localized: "location_description"),
            imageName: "location.fill",
            primaryButtonTitle: String(localized: "allow_location"),
            secondaryButtonTitle: String(localized: "skip_for_now"),
            isLastPage: false
        ),
        OnboardingPage(
            id: 4,
            title: String(localized: "youre_all_set"),
            subtitle: String(localized: "ready_to_get_started"),
            description: String(localized: "final_description"),
            imageName: "star.fill",
            primaryButtonTitle: String(localized: "start_using_app"),
            secondaryButtonTitle: nil,
            isLastPage: true
        )
    ]
}
