//
//  LocationManager.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

//import Foundation
//import CoreLocation
//import Combine
//
//final class LocationManager: NSObject, ObservableObject, @unchecked Sendable {
//    @Published var lastLocation: CLLocationCoordinate2D?
//    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
//
//    private let manager = CLLocationManager()
//
//    override init() {
//        super.init()
//        manager.delegate = self
//        manager.desiredAccuracy = kCLLocationAccuracyKilometer
//    }
//
//    func requestLocation() {
//        manager.requestWhenInUseAuthorization()
//        manager.requestLocation()
//    }
//}
//
//extension LocationManager: CLLocationManagerDelegate {
//    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
//        authorizationStatus = status
//        if status == .authorizedWhenInUse || status == .authorizedAlways {
//            manager.requestLocation()
//        }
//    }
//
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        if let loc = locations.first {
//            lastLocation = loc.coordinate
//        }
//    }
//
//    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
//        print("Location error:", error)
//    }
//}

//import Foundation
//import CoreLocation
//import Combine
//
//final class LocationManager: NSObject, ObservableObject {
//    @Published var lastLocation: CLLocationCoordinate2D?
//    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
//
//    private let manager = CLLocationManager()
//
//    override init() {
//        super.init()
//        manager.delegate = self
//        manager.desiredAccuracy = kCLLocationAccuracyKilometer
//    }
//
//    func requestLocation() {
//        let status = manager.authorizationStatus
//        if status == .notDetermined {
//            manager.requestWhenInUseAuthorization()
//        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
//            manager.requestLocation()
//        }
//    }
//}
//
//extension LocationManager: CLLocationManagerDelegate {
//    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
//        authorizationStatus = status
//        if status == .authorizedWhenInUse || status == .authorizedAlways {
//            manager.requestLocation()
//        }
//    }
//
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        if let loc = locations.first {
//            lastLocation = loc.coordinate
//        }
//    }
//
//    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
//        print("Location error:", error)
//    }
//}

//no flcker test
import Foundation
import CoreLocation
import Combine

final class LocationManager: NSObject, ObservableObject, @unchecked Sendable {
    @Published var lastLocation: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var locationError: AppError?
    @Published var isRequestingLocation: Bool = false

    private let manager = CLLocationManager()
    private var locationRequestTimeout: Timer?

    override init() {
        super.init()
        print("📍 Initializing LocationManager...")
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        print("✅ LocationManager initialized successfully")
    }

    func requestLocation() {
        Logger.location("Requesting location", level: .info)
        locationError = nil
        isRequestingLocation = true
        
        // First check if location services are enabled globally
        guard CLLocationManager.locationServicesEnabled() else {
            Logger.location("Location services disabled", level: .error)
            DispatchQueue.main.async {
                self.locationError = .locationServiceDisabled
                self.isRequestingLocation = false
            }
            return
        }
        
        switch manager.authorizationStatus {
        case .notDetermined:
            Logger.location("Requesting location permission", level: .info)
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            Logger.location("Location permission granted, requesting location", level: .info)
            startLocationRequest()
        case .denied, .restricted:
            Logger.location("Location permission denied", level: .error)
            locationError = .locationPermissionDenied
            isRequestingLocation = false
        @unknown default:
            Logger.location("Unknown location authorization status", level: .error)
            locationError = .locationUnavailable
            isRequestingLocation = false
        }
    }
    
    private func startLocationRequest() {
        // Set a timeout for location request
        locationRequestTimeout = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.locationError = .locationTimeout
            }
        }
        
        manager.requestLocation()
    }
    
    private func stopLocationRequest() {
        locationRequestTimeout?.invalidate()
        locationRequestTimeout = nil
        isRequestingLocation = false
    }
}

extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        locationError = nil
        
        // First check if location services are enabled globally
        guard CLLocationManager.locationServicesEnabled() else {
            DispatchQueue.main.async {
                self.locationError = .locationServiceDisabled
            }
            return
        }
        
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationRequest()
        case .denied, .restricted:
            locationError = .locationPermissionDenied
        case .notDetermined:
            break
        @unknown default:
            locationError = .locationUnavailable
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        stopLocationRequest()
        locationError = nil
        
        if let location = locations.first {
            Logger.location("Location received: \(location.coordinate.latitude), \(location.coordinate.longitude)", level: .info)
            lastLocation = location.coordinate
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        stopLocationRequest()
        
        let appError: AppError
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                appError = .locationPermissionDenied
            case .locationUnknown:
                appError = .locationUnavailable
            case .network:
                appError = .networkConnectionFailed
            default:
                appError = .locationUnavailable
            }
        } else {
            appError = .locationUnavailable
        }
        
        locationError = appError
        Logger.error(appError, context: "Location request failed", category: .location)
    }
}

// Make CLLocationCoordinate2D Equatable for removeDuplicates
extension CLLocationCoordinate2D: @retroactive Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}

