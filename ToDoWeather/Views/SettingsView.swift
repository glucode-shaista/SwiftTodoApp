//
//  SettingsView.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var onboardingManager: OnboardingManager
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationView {
            List {
                Section("App Information") {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                        Text(String(localized: "version"))
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "person.circle")
                            .foregroundColor(.green)
                        Text(String(localized: "developer"))
                        Spacer()
                        Text("Shaista Naran Kara")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Features") {
                    HStack {
                        Image(systemName: "checkmark.square")
                            .foregroundColor(.blue)
                        VStack(alignment: .leading) {
                            Text(String(localized: "task_management"))
                                .font(.headline)
                            Text(String(localized: "organize_track_tasks"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    HStack {
                        Image(systemName: "cloud.sun")
                            .foregroundColor(.orange)
                        VStack(alignment: .leading) {
                            Text(String(localized: "weather_integration"))
                                .font(.headline)
                            Text(String(localized: "weather_aware_suggestions"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // UNCOMMENT FOR DEMO - Quick onboarding reset
                
                Section("Demo") {
                    Button(action: {
                        onboardingManager.resetOnboarding()
                    }) {
                        HStack {
                            Image(systemName: "play.circle")
                                .foregroundColor(.blue)
                            Text(String(localized: "show_onboarding"))
                                .foregroundColor(.blue)
                        }
                    }
                }
                
            }
            .navigationTitle(String(localized: "settings"))
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(OnboardingManager())
}