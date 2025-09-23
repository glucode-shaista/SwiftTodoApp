//import Foundation
//import Security
//import OSLog
//
///// Manages API key rotation, expiration, and secure storage
//public class APIKeyManager: ObservableObject, @unchecked Sendable {
//    static let shared = APIKeyManager()
//    
//    @Published var currentAPIKey: String
//    @Published var keyExpirationDate: Date?
//    @Published var isKeyExpired: Bool = false
//    
//    private let keychain = KeychainManager()
//    private let keyRotationInterval: TimeInterval = 30 * 24 * 60 * 60 // 30 days
//    private let keyExpirationWarningDays = 7 // Warn 7 days before expiration
//    
//    private init() {
//        // Load current API key from secure storage or fallback to config
//        self.currentAPIKey = Self.loadCurrentAPIKey()
//        self.keyExpirationDate = Self.loadKeyExpirationDate()
//        self.isKeyExpired = Self.checkKeyExpiration()
//        
//        // Schedule key rotation check
//        scheduleKeyRotationCheck()
//    }
//    
//    // MARK: - Public Interface
//    
//    /// Get the current valid API key
//    func getCurrentAPIKey() -> String {
//        // Check if key is expired and needs rotation
//        if isKeyExpired {
//            Logger.warning("API key is expired, attempting rotation", category: .network)
//            rotateAPIKey()
//        }
//        
//        return currentAPIKey
//    }
//    
//    /// Rotate the API key to a new one
//    func rotateAPIKey() {
//        Logger.info("Starting API key rotation", category: .network)
//        
//        // In a real app, this would:
//        // 1. Call your backend to generate a new key
//        // 2. Validate the new key works
//        // 3. Update the stored key
//        // 4. Notify other parts of the app
//        
//        // For now, we'll simulate key rotation
//        let newKey = generateNewAPIKey()
//        let newExpirationDate = Date().addingTimeInterval(keyRotationInterval)
//        
//        // Store new key securely
//        if keychain.store(key: newKey, for: "weather_api_key") {
//            currentAPIKey = newKey
//            keyExpirationDate = newExpirationDate
//            isKeyExpired = false
//            
//            // Store expiration date
//            UserDefaults.standard.set(newExpirationDate, forKey: "api_key_expiration")
//            
//            Logger.info("API key rotated successfully", category: .network)
//        } else {
//            Logger.error("Failed to store new API key", category: .network)
//        }
//    }
//    
//    /// Check if key rotation is needed
//    func checkKeyRotationNeeded() -> Bool {
//        guard let expirationDate = keyExpirationDate else { return false }
//        
//        let daysUntilExpiration = Calendar.current.dateComponents([.day], from: Date(), to: expirationDate).day ?? 0
//        
//        if daysUntilExpiration <= 0 {
//            isKeyExpired = true
//            return true
//        } else if daysUntilExpiration <= keyExpirationWarningDays {
//            Logger.warning("API key expires in \(daysUntilExpiration) days", category: .network)
//        }
//        
//        return false
//    }
//    
//    // MARK: - Private Methods
//    
//    private static func loadCurrentAPIKey() -> String {
//        // Try to load from keychain first
//        if let keychainKey = KeychainManager().retrieve(key: "weather_api_key") {
//            Logger.debug("API key loaded from keychain", category: .network)
//            return keychainKey
//        }
//        
//        // Fallback to Info.plist
//        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String {
//            Logger.debug("API key loaded from Info.plist (fallback)", category: .network)
//            return plistKey
//        }
//        
//        // Last resort - fatal error
//        fatalError("No API key available in keychain or Info.plist")
//    }
//    
//    private static func loadKeyExpirationDate() -> Date? {
//        return UserDefaults.standard.object(forKey: "api_key_expiration") as? Date
//    }
//    
//    private static func checkKeyExpiration() -> Bool {
//        guard let expirationDate = loadKeyExpirationDate() else { return false }
//        return Date() > expirationDate
//    }
//    
//    private func generateNewAPIKey() -> String {
//        // In a real app, this would call your backend
//        // For now, we'll generate a mock key
//        let timestamp = Int(Date().timeIntervalSince1970)
//        return "mock_key_\(timestamp)_\(UUID().uuidString.prefix(8))"
//    }
//    
//    private func scheduleKeyRotationCheck() {
//        // Check key rotation every hour
//        Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
//            DispatchQueue.main.async {
//                if self?.checkKeyRotationNeeded() == true {
//                    self?.rotateAPIKey()
//                }
//            }
//        }
//    }
//}
//
//// MARK: - Keychain Manager
//
//public class KeychainManager {
//    private let service = Bundle.main.bundleIdentifier ?? "com.todoweather.app"
//    
//    func store(key: String, for identifier: String) -> Bool {
//        let data = key.data(using: .utf8)!
//        
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrService as String: service,
//            kSecAttrAccount as String: identifier,
//            kSecValueData as String: data,
//            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
//        ]
//        
//        // Delete existing item first
//        SecItemDelete(query as CFDictionary)
//        
//        // Add new item
//        let status = SecItemAdd(query as CFDictionary, nil)
//        
//        if status == errSecSuccess {
//            Logger.debug("Key stored securely in keychain", category: .network)
//            return true
//        } else {
//            Logger.error("Failed to store key in keychain: \(status)", category: .network)
//            return false
//        }
//    }
//    
//    func retrieve(key identifier: String) -> String? {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrService as String: service,
//            kSecAttrAccount as String: identifier,
//            kSecReturnData as String: true,
//            kSecMatchLimit as String: kSecMatchLimitOne
//        ]
//        
//        var result: AnyObject?
//        let status = SecItemCopyMatching(query as CFDictionary, &result)
//        
//        if status == errSecSuccess,
//           let data = result as? Data,
//           let key = String(data: data, encoding: .utf8) {
//            Logger.debug("Key retrieved from keychain", category: .network)
//            return key
//        } else {
//            Logger.debug("No key found in keychain", category: .network)
//            return nil
//        }
//    }
//    
//    func delete(key identifier: String) -> Bool {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrService as String: service,
//            kSecAttrAccount as String: identifier
//        ]
//        
//        let status = SecItemDelete(query as CFDictionary)
//        
//        if status == errSecSuccess {
//            Logger.debug("Key deleted from keychain", category: .network)
//            return true
//        } else {
//            Logger.error("Failed to delete key from keychain: \(status)", category: .network)
//            return false
//        }
//    }
//}


//import Foundation
//import OSLog
//
///// Manages API key securely, dev-friendly
//@MainActor
//public class APIKeyManager: ObservableObject, @unchecked Sendable {
//    static let shared = APIKeyManager()
//    
//    @Published var currentAPIKey: String
//    
//    private init() {
//        // Load API key from Info.plist (should be set via build settings)
//        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String,
//           !plistKey.isEmpty,
//           plistKey != "$(WEATHER_API_KEY)" {
//            self.currentAPIKey = plistKey
//            Logger.debug("API key loaded from configuration", category: .network)
//        } else {
//            // No API key configured - this should be set up properly
//            Logger.error("WEATHER_API_KEY not configured. Please set it in Xcode build settings.", category: .network)
//            self.currentAPIKey = ""
//        }
//    }
//    
//    /// Get the current key
//    func getCurrentAPIKey() -> String {
//        return currentAPIKey
//    }
//}


import Foundation
import Security
import OSLog

/// Manages API key rotation, expiration, and secure storage
@MainActor
public class APIKeyManager: ObservableObject, @unchecked Sendable {
    static let shared = APIKeyManager()
    
    @Published var currentAPIKey: String
    @Published var keyExpirationDate: Date?
    @Published var isKeyExpired: Bool = false
    
    private let keyRotationInterval: TimeInterval = AppConstants.Network.keyRotationInterval
    private let keyExpirationWarningDays = AppConstants.Network.keyExpirationWarningDays
    private var rotationTimer: Timer?
    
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
            Task {
                await rotateAPIKey()
            }
        }
        
        return currentAPIKey
    }
    
    /// Rotate the API key to a new one
    func rotateAPIKey() async {
        Logger.info("Starting API key rotation", category: .network)
        
        // In a real app, this would:
        // 1. Call your backend to generate a new key
        // 2. Validate the new key works
        // 3. Update the stored key
        // 4. Notify other parts of the app
        
        // For now, we'll simulate key rotation with a new key from build settings
        let newKey = generateNewAPIKey()
        let newExpirationDate = Date().addingTimeInterval(keyRotationInterval)
        
        // Store new key securely
        if storeKeySecurely(newKey) {
            currentAPIKey = newKey
            keyExpirationDate = newExpirationDate
            isKeyExpired = false
            
            // Store expiration date
            storeKeyExpiration(newExpirationDate)
            
            Logger.info("API key rotated successfully", category: .network)
        } else {
            Logger.error("Failed to store new API key", category: .network)
        }
    }
    
    // MARK: - Private Methods
    
    private static func loadCurrentAPIKey() -> String {
        // Try to load from secure storage first
        if let secureKey = retrieveKeySecurely() {
            Logger.debug("API key loaded from secure storage", category: .network)
            return secureKey
        }
        
        // Fallback to Info.plist
        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String,
           !plistKey.isEmpty,
           plistKey != "$(WEATHER_API_KEY)" {
            Logger.debug("API key loaded from Info.plist (fallback)", category: .network)
            return plistKey
        }
        
        Logger.error("No API key found in secure storage or Info.plist", category: .network)
        fatalError("❌ WEATHER_API_KEY is not configured in Info.plist or Build Settings")
    }
    
    private static func loadKeyExpirationDate() -> Date? {
        if let expirationData = UserDefaults.standard.data(forKey: "api_key_expiration"),
           let expirationDate = try? JSONDecoder().decode(Date.self, from: expirationData) {
            return expirationDate
        }
        return nil
    }
    
    private static func checkKeyExpiration() -> Bool {
        guard let expirationDate = loadKeyExpirationDate() else { return false }
        return Date() > expirationDate
    }
    
    private func scheduleKeyRotationCheck() {
        // Check for key expiration every hour
        rotationTimer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.checkAndRotateIfNeeded()
            }
        }
    }
    
    private func checkAndRotateIfNeeded() async {
        guard let expirationDate = keyExpirationDate else { return }
        
        let daysUntilExpiration = Calendar.current.dateComponents([.day], from: Date(), to: expirationDate).day ?? 0
        
        if daysUntilExpiration <= 0 {
            Logger.warning("API key has expired, rotating immediately", category: .network)
            await rotateAPIKey()
        } else if daysUntilExpiration <= keyExpirationWarningDays {
            Logger.warning("API key expires in \(daysUntilExpiration) days", category: .network)
        }
    }
    
    private func generateNewAPIKey() -> String {
        // In a real app, this would call your backend API
        // For now, we'll use the same key from build settings
        return Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String ?? ""
    }
    
    private func storeKeySecurely(_ key: String) -> Bool {
        // Store in UserDefaults for simplicity (in production, use Keychain)
        UserDefaults.standard.set(key, forKey: "secure_api_key")
        return true
    }
    
    private static func retrieveKeySecurely() -> String? {
        // Retrieve from UserDefaults for simplicity (in production, use Keychain)
        return UserDefaults.standard.string(forKey: "secure_api_key")
    }
    
    private func storeKeyExpiration(_ date: Date) {
        if let data = try? JSONEncoder().encode(date) {
            UserDefaults.standard.set(data, forKey: "api_key_expiration")
        }
    }
    
    deinit {
        // Timer will be automatically invalidated when the object is deallocated
        // No need to manually invalidate in deinit due to concurrency constraints
    }
}