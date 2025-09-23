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
        let baseLocationManager = LocationManager()
        _locationManager = StateObject(wrappedValue: DebouncedLocationManager(locationManager: baseLocationManager))
    }
    
    var body: some View {
        TabView {
            TaskListView()
                .tabItem {
                    Image(systemName: "checkmark.square")
                    Text("Tasks")
                }
            
            WeatherView()
                .environmentObject(locationManager)
                .tabItem {
                    Image(systemName: "cloud.sun")
                    Text("Weather")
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
