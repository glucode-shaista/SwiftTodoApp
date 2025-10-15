//
//  MainTabView.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var locationManager: DebouncedLocationManager
    
    init() {
        // Initialize location manager with error handling
        do {
            print("🏗️ Initializing MainTabView...")
            let baseLocationManager = LocationManager()
            _locationManager = StateObject(wrappedValue: DebouncedLocationManager(locationManager: baseLocationManager))
            print("✅ MainTabView initialized successfully")
        } catch {
            print("⚠️ MainTabView initialization failed: \(error)")
            // Create a minimal location manager as fallback
            let baseLocationManager = LocationManager()
            _locationManager = StateObject(wrappedValue: DebouncedLocationManager(locationManager: baseLocationManager))
            print("✅ MainTabView fallback initialization completed")
        }
    }
    
    var body: some View {
        TabView {
            TaskListView()
                .tabItem {
                    Image(systemName: "checkmark.square")
                    Text(String(localized: "tasks"))
                }
            
            WeatherView()
                .environmentObject(locationManager)
                .tabItem {
                    Image(systemName: "cloud.sun")
                    Text(String(localized: "weather"))
                }
            
             SettingsView()
                 .tabItem {
                     Image(systemName: "gear")
                     Text(String(localized: "settings"))
                 }
        }
    }
}

// Preview
struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
    }
}
