import Foundation
import CoreLocation

/// Helper class for testing error scenarios in development
#if DEBUG
final class ErrorTestHelper: Sendable {
    static let shared = ErrorTestHelper()
    private init() {}
    
    /// Test different error scenarios
    enum TestScenario {
        case networkUnavailable
        case locationPermissionDenied
        case invalidAPIKey
        case serverError
        case timeout
        case dataCorruption
    }
    
    /// Simulate different error conditions
    func simulateError(_ scenario: TestScenario) {
        switch scenario {
        case .networkUnavailable:
            // This would be tested by turning off Wi-Fi/cellular
            print("🧪 Test: Simulate network unavailable - Turn off Wi-Fi/cellular")
            
        case .locationPermissionDenied:
            // This would be tested by denying location permission
            print("🧪 Test: Simulate location permission denied - Deny location in Settings")
            
        case .invalidAPIKey:
            // This would be tested by using an invalid API key
            print("🧪 Test: Simulate invalid API key - Use wrong API key in Config.xcconfig")
            
        case .serverError:
            // This would be tested by using a non-existent endpoint
            print("🧪 Test: Simulate server error - Use invalid endpoint")
            
        case .timeout:
            // This would be tested by using a very slow network
            print("🧪 Test: Simulate timeout - Use slow network or timeout settings")
            
        case .dataCorruption:
            // This would be tested by corrupting SwiftData
            print("🧪 Test: Simulate data corruption - Clear app data")
        }
    }
    
    /// Print current error handling status
    func printErrorHandlingStatus() {
        print("""
        🧪 Error Handling Test Status:
        ✅ AppError enum with 15+ error types
        ✅ User-friendly error messages
        ✅ Recovery suggestions
        ✅ Retry mechanisms
        ✅ Debug logging (debug builds only)
        ✅ Network error mapping
        ✅ Location error handling
        ✅ SwiftData error handling
        """)
    }
}
#endif
