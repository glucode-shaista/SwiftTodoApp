//
//  WeatherViewModel.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

//import Foundation
//
//@MainActor
//class WeatherViewModel: ObservableObject {
//    @Published var weather: WeatherResponse?
//    private let service = WeatherService()
//    
//    func load(for location: String) async {
//        do {
//            weather = try await service.fetchWeather(for: location)
//        } catch {
//            print("Error loading weather:", error)
//        }
//    }
//}


//Exact Location
//import CoreLocation
//
//@MainActor
//class WeatherViewModel: ObservableObject {
//    @Published var weather: WeatherResponse?
//    private let service = WeatherService()
//    
//    func load(for coordinate: CLLocationCoordinate2D) async {
//        do {
//            weather = try await service.fetchWeather(for: coordinate)
//        } catch {
//            print("Error loading weather:", error)
//        }
//    }
//}

//show a loading indicator and display errors in the UI
//import CoreLocation
//
//@MainActor
//class WeatherViewModel: ObservableObject {
//    @Published var weather: WeatherResponse?
//    @Published var isLoading = false
//    @Published var errorMessage: String?
//    
//    private let service = WeatherService()
//    
//    func load(for coordinate: CLLocationCoordinate2D) async {
//        isLoading = true
//        errorMessage = nil
//        do {
//            weather = try await service.fetchWeather(for: coordinate)
//        } catch {
//            errorMessage = "Failed to load weather: \(error.localizedDescription)"
//            print(error)
//        }
//        isLoading = false
//    }
//}


//no flicker test
import Foundation
import CoreLocation

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var weather: WeatherResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var canRetry = false
    @Published var lastError: AppError?

    private let service = WeatherService()
    private var isFetching = false // prevents overlapping fetches

    func load(for coordinate: CLLocationCoordinate2D) async {
        guard !isFetching else { return }
        isFetching = true
        isLoading = true
        errorMessage = nil
        canRetry = false
        lastError = nil
        
        do {
            weather = try await service.fetchWeather(for: coordinate)
            // Clear any previous errors on success
            errorMessage = nil
            lastError = nil
        } catch let appError as AppError {
            handleAppError(appError)
        } catch {
            let appError = ErrorHandler.mapToAppError(error)
            handleAppError(appError)
        }
        
        isLoading = false
        isFetching = false
    }
    
    private func handleAppError(_ error: AppError) {
        lastError = error
        errorMessage = error.localizedDescription
        canRetry = error.isRetryable
        
        ErrorHandler.logError(error, context: "WeatherViewModel.load")
    }
    
    func retry() {
        guard canRetry, let currentError = lastError else { return }
        
        // For location-related errors, we might need to request location again
        if case .weatherLocationUnavailable = currentError {
            // This would typically trigger a new location request
            // The view should handle this by requesting location again
        }
        
        // Clear error state and allow retry
        errorMessage = nil
        canRetry = false
        lastError = nil
    }
}

