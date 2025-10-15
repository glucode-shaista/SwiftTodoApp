import SwiftUI

/// A reusable error view component with retry functionality
struct ErrorView: View {
    let error: AppError
    let onRetry: (() -> Void)?
    let onDismiss: (() -> Void)?
    @State private var isRetrying: Bool = false
    
    init(error: AppError, onRetry: (() -> Void)? = nil, onDismiss: (() -> Void)? = nil) {
        self.error = error
        self.onRetry = onRetry
        self.onDismiss = onDismiss
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Error Icon
            Image(systemName: iconName)
                .font(.system(size: 48))
                .foregroundColor(iconColor)
                .accessibilityLabel("Error icon")
                .accessibilityHidden(true) // Hide from VoiceOver since the error message describes it
            
            // Error Title
            Text(errorTitle)
                .font(.headline)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            
            // Error Description
            Text(error.localizedDescription)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .accessibilityLabel("Error description: \(error.localizedDescription)")
            
            // Recovery Suggestion
            if let recoverySuggestion = error.recoverySuggestion {
                Text(recoverySuggestion)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .accessibilityLabel("Recovery suggestion: \(recoverySuggestion)")
                    .accessibilityAddTraits(.isStaticText)
            }
            
            // Action Buttons
            HStack(spacing: 12) {
                // For location errors, show "Open Settings" instead of "Dismiss"
                if shouldShowSettingsButton {
                    Button(String(localized: "open_settings_button")) {
                        openSettings()
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Open Settings")
                    .accessibilityHint("Opens the Settings app to enable location access")
                } else if let onDismiss = onDismiss {
                    Button(String(localized: "dismiss_button"), action: onDismiss)
                        .buttonStyle(.bordered)
                        .accessibilityLabel("Dismiss error")
                        .accessibilityHint("Close this error message")
                }
                
            if error.isRetryable, let onRetry = onRetry {
                Button(action: {
                    isRetrying = true
                    onRetry()
                    // Reset retry state after a delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        isRetrying = false
                    }
                }) {
                    HStack {
                        if isRetrying {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                        Text(isRetrying ? String(localized: "retrying_operation") : String(localized: "try_again"))
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isRetrying)
                .accessibilityLabel(isRetrying ? "Retrying operation" : "Try again")
                .accessibilityHint(isRetrying ? "Operation is being retried" : "Retry the failed operation")
            }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    // MARK: - Computed Properties
    
    private var iconName: String {
        switch error {
        case .weatherServiceUnavailable, .weatherDataInvalid, .weatherAPILimitExceeded, .weatherNetworkError:
            return "cloud.rain"
        case .weatherLocationUnavailable, .locationPermissionDenied, .locationServiceDisabled, .locationTimeout, .locationUnavailable:
            return "location.slash"
        case .dataSaveFailed, .dataLoadFailed, .dataCorrupted:
            return "externaldrive.badge.exclamationmark"
        case .configurationMissing, .configurationInvalid:
            return "gear.badge.xmark"
        case .networkUnavailable, .networkTimeout, .networkConnectionFailed:
            return "wifi.exclamationmark"
        }
    }
    
    private var iconColor: Color {
        switch error {
        case .weatherServiceUnavailable, .weatherDataInvalid, .weatherAPILimitExceeded, .weatherNetworkError:
            return .orange
        case .locationPermissionDenied, .locationServiceDisabled:
            return .red
        case .locationTimeout, .locationUnavailable, .weatherLocationUnavailable:
            return .yellow
        case .dataSaveFailed, .dataLoadFailed, .dataCorrupted:
            return .red
        case .configurationMissing, .configurationInvalid:
            return .red
        case .networkUnavailable, .networkTimeout, .networkConnectionFailed:
            return .blue
        }
    }
    
    private var errorTitle: String {
        switch error {
        case .weatherServiceUnavailable, .weatherDataInvalid, .weatherAPILimitExceeded, .weatherNetworkError:
            return "Weather Unavailable"
        case .locationPermissionDenied, .locationServiceDisabled:
            return "Location Access Required"
        case .locationTimeout, .locationUnavailable, .weatherLocationUnavailable:
            return "Location Problem"
        case .dataSaveFailed, .dataLoadFailed, .dataCorrupted:
            return "Data Error"
        case .configurationMissing, .configurationInvalid:
            return "Configuration Error"
        case .networkUnavailable, .networkTimeout, .networkConnectionFailed:
            return "Network Error"
        }
    }
    
    private var shouldShowSettingsButton: Bool {
        switch error {
        case .locationPermissionDenied, .locationServiceDisabled:
            return true
        case .configurationMissing, .configurationInvalid:
            return false // Configuration errors can't be fixed in Settings
        default:
            return false
        }
    }
    
    // MARK: - Actions
    
    private func openSettings() {
        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsUrl)
        }
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        ErrorView(
            error: .locationPermissionDenied,
            onRetry: { Logger.info("Retry tapped", category: .ui) },
            onDismiss: { Logger.info("Dismiss tapped", category: .ui) }
        )
        
        ErrorView(
            error: .weatherServiceUnavailable,
            onRetry: { Logger.info("Retry tapped", category: .ui) }
        )
        
        ErrorView(
            error: .networkUnavailable,
            onRetry: { Logger.info("Retry tapped", category: .ui) }
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
