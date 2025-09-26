//
//  DebouncedLocationManager.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import Foundation
import CoreLocation
import Combine

/// A location manager that debounces location updates to prevent excessive API calls
class DebouncedLocationManager: ObservableObject, @unchecked Sendable {
    @Published var lastLocation: CLLocationCoordinate2D?
    @Published var locationError: AppError?
    @Published var isRequestingLocation: Bool = false
    
    private let locationManager: LocationManager
    private var cancellables = Set<AnyCancellable>()
    private var debounceTimer: Timer?
    private let debounceInterval: TimeInterval = AppConstants.Location.debounceInterval
    
    init(locationManager: LocationManager = LocationManager()) {
        print("🔄 Initializing DebouncedLocationManager...")
        self.locationManager = locationManager
        setupLocationUpdates()
        
        // Don't request location immediately - wait for user to go to Weather tab
        // This prevents crashes on app launch
        print("✅ DebouncedLocationManager initialized successfully")
    }
    
    private func setupLocationUpdates() {
        // Listen to location updates from the base location manager
        locationManager.$lastLocation
            .compactMap { $0 }
            .sink { [weak self] location in
                self?.handleLocationUpdate(location)
            }
            .store(in: &cancellables)
        
        // Listen to location errors
        locationManager.$locationError
            .sink { [weak self] error in
                self?.locationError = error
                if error != nil {
                    self?.isRequestingLocation = false
                }
            }
            .store(in: &cancellables)
        
        // Listen to location request state
        locationManager.$isRequestingLocation
            .sink { [weak self] isRequesting in
                self?.isRequestingLocation = isRequesting
            }
            .store(in: &cancellables)
    }
    
    private func handleLocationUpdate(_ location: CLLocationCoordinate2D) {
        // Cancel previous timer
        debounceTimer?.invalidate()
        
        // Start new debounce timer
        debounceTimer = Timer.scheduledTimer(withTimeInterval: debounceInterval, repeats: false) { [weak self] _ in
            self?.updateLocation(location)
        }
        
        Logger.debug("Location update debounced for \(debounceInterval) seconds", category: .location)
    }
    
    private func updateLocation(_ location: CLLocationCoordinate2D) {
        // Only update if location has actually changed significantly
        if let lastLocation = lastLocation {
            let distance = CLLocation(latitude: lastLocation.latitude, longitude: lastLocation.longitude)
                .distance(from: CLLocation(latitude: location.latitude, longitude: location.longitude))
            
            // Only update if moved more than minimum distance
            if distance < AppConstants.Location.minimumDistanceChange {
                Logger.debug("Location change too small (\(Int(distance))m), ignoring", category: .location)
                return
            }
        } else {
            Logger.debug("First location received, updating immediately", category: .location)
        }
        
        lastLocation = location
        isRequestingLocation = false
        Logger.debug("Location updated after debounce: \(location.latitude), \(location.longitude)", category: .location)
    }
    
    func requestLocation() {
        // Prevent multiple simultaneous location requests
        guard !isRequestingLocation else {
            Logger.debug("Location request already in progress, skipping", category: .location)
            return
        }
        
        Logger.debug("Requesting location from DebouncedLocationManager", category: .location)
        isRequestingLocation = true
        locationManager.requestLocation()
    }
    
    var authorizationStatus: CLAuthorizationStatus {
        locationManager.authorizationStatus
    }
    
    deinit {
        debounceTimer?.invalidate()
    }
}
