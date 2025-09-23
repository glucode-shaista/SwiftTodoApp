# 🧪 Error Testing Guide

## Quick Testing Instructions

### 1. Test Network Error (No Internet)
- Turn off WiFi and cellular data
- Open app → Weather tab
- **Expected**: "Network Error" with "Try Again" button

### 2. Test Location Permission Error
- Go to Settings → Privacy & Security → Location Services
- Find ToDoWeather → Set to "Never"
- Open app → Weather tab
- **Expected**: "Location Access Required" with "Open Settings" button

### 3. Test Location Services Disabled
- Go to Settings → Privacy & Security → Location Services
- Turn OFF Location Services completely
- Open app → Weather tab
- **Expected**: "Location Access Required" with "Open Settings" button

### 4. Test API Error (Configuration Error)
- In `WeatherService.swift`, uncomment the test API key line:
  ```swift
  // Change this:
  let urlString = "\(configuration.weatherForecastEndpoint)?key=\(configuration.weatherAPIKey)&q=\(query)&days=7&aqi=no&alerts=no"
  
  // To this:
  let urlString = "\(configuration.weatherForecastEndpoint)?key=invalid_api_key_for_testing&q=\(query)&days=7&aqi=no&alerts=no"
  ```
- Build and run app → Weather tab
- **Expected**: "Configuration Error" with "Dismiss" button

### 5. Test Network Connectivity (Fallback Location)
- In `WeatherView.swift`, uncomment the fallback location code:
  ```swift
  // Uncomment these lines:
  Task {
      let fallbackCoord = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
      await loadWeather(for: fallbackCoord)
  }
  ```
- Turn off WiFi → Open app → Weather tab
- **Expected**: "Network Error" (instead of location error)

## After Testing
- Comment out the test code again
- App returns to normal behavior
- All error handling remains functional
