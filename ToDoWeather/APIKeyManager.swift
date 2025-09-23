import Foundation
import Security
import OSLog

/// Manages API key rotation, expiration, and secure storage
public class APIKeyManager: ObservableObject, @unchecked Sendable {
    static let shared = APIKeyManager()
    
    @Published var currentAPIKey: String
    @Published var keyExpirationDate: Date?
    @Published var isKeyExpired: Bool = false
    
    private let keychain = KeychainManager()
    private let keyRotationInterval: TimeInterval = 30 * 24 * 60 * 60 // 30 days
    private let keyExpirationWarningDays = 7 // Warn 7 days before expiration
    
    private init() {
        // Load current API key from secure storage or fallback to config
        self.currentAPIKey = Self.loadCurrentAPIKey()
        self.keyExpirationDate = Self.loadKeyExpirationDate()
        self.isKeyExpired = Self.checkKeyExpiration()
        
        // Schedule key rotation check
        scheduleKeyRotationCheck()
    }
    
    // MARK: - Public Interface
    
    /// Get the current valid API key
    func getCurrentAPIKey() -> String {
        // Check if key is expired and needs rotation
        if isKeyExpired {
            Logger.warning("API key is expired, attempting rotation", category: .network)
            rotateAPIKey()
        }
        
        return currentAPIKey
    }
    
    /// Rotate the API key to a new one
    func rotateAPIKey() {
        Logger.info("Starting API key rotation", category: .network)
        
        // In a real app, this would:
        // 1. Call your backend to generate a new key
        // 2. Validate the new key works
        // 3. Update the stored key
        // 4. Notify other parts of the app
        
        // For now, we'll simulate key rotation
        let newKey = generateNewAPIKey()
        let newExpirationDate = Date().addingTimeInterval(keyRotationInterval)
        
        // Store new key securely
        if keychain.store(key: newKey, for: "weather_api_key") {
            currentAPIKey = newKey
            keyExpirationDate = newExpirationDate
            isKeyExpired = false
            
            // Store expiration date
            UserDefaults.standard.set(newExpirationDate, forKey: "api_key_expiration")
            
            Logger.info("API key rotated successfully", category: .network)
        } else {
            Logger.error("Failed to store new API key", category: .network)
        }
    }
    
    /// Check if key rotation is needed
    func checkKeyRotationNeeded() -> Bool {
        guard let expirationDate = keyExpirationDate else { return false }
        
        let daysUntilExpiration = Calendar.current.dateComponents([.day], from: Date(), to: expirationDate).day ?? 0
        
        if daysUntilExpiration <= 0 {
            isKeyExpired = true
            return true
        } else if daysUntilExpiration <= keyExpirationWarningDays {
            Logger.warning("API key expires in \(daysUntilExpiration) days", category: .network)
        }
        
        return false
    }
    
    // MARK: - Private Methods
    
    private static func loadCurrentAPIKey() -> String {
        // Try to load from keychain first
        if let keychainKey = KeychainManager().retrieve(key: "weather_api_key") {
            Logger.debug("API key loaded from keychain", category: .network)
            return keychainKey
        }
        
        // Fallback to Info.plist
        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String {
            Logger.debug("API key loaded from Info.plist (fallback)", category: .network)
            return plistKey
        }
        
        // Last resort - fatal error
        fatalError("No API key available in keychain or Info.plist")
    }
    
    private static func loadKeyExpirationDate() -> Date? {
        return UserDefaults.standard.object(forKey: "api_key_expiration") as? Date
    }
    
    private static func checkKeyExpiration() -> Bool {
        guard let expirationDate = loadKeyExpirationDate() else { return false }
        return Date() > expirationDate
    }
    
    private func generateNewAPIKey() -> String {
        // In a real app, this would call your backend
        // For now, we'll generate a mock key
        let timestamp = Int(Date().timeIntervalSince1970)
        return "mock_key_\(timestamp)_\(UUID().uuidString.prefix(8))"
    }
    
    private func scheduleKeyRotationCheck() {
        // Check key rotation every hour
        Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                if self?.checkKeyRotationNeeded() == true {
                    self?.rotateAPIKey()
                }
            }
        }
    }
}

// MARK: - Keychain Manager

public class KeychainManager {
    private let service = Bundle.main.bundleIdentifier ?? "com.todoweather.app"
    
    func store(key: String, for identifier: String) -> Bool {
        let data = key.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: identifier,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Delete existing item first
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status == errSecSuccess {
            Logger.debug("Key stored securely in keychain", category: .network)
            return true
        } else {
            Logger.error("Failed to store key in keychain: \(status)", category: .network)
            return false
        }
    }
    
    func retrieve(key identifier: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: identifier,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let key = String(data: data, encoding: .utf8) {
            Logger.debug("Key retrieved from keychain", category: .network)
            return key
        } else {
            Logger.debug("No key found in keychain", category: .network)
            return nil
        }
    }
    
    func delete(key identifier: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: identifier
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        if status == errSecSuccess {
            Logger.debug("Key deleted from keychain", category: .network)
            return true
        } else {
            Logger.error("Failed to delete key from keychain: \(status)", category: .network)
            return false
        }
    }
}
