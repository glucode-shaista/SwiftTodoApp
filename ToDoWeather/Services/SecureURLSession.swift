import Foundation
import OSLog

/// Secure URLSession configuration with certificate pinning and security hardening
public final class SecureURLSession: NSObject, @unchecked Sendable {
    static let shared = SecureURLSession()
    
    private var session: URLSession
    private let pinnedCertificates: [Data]
    
    // MARK: - Certificate Pinning Configuration
    
    override private init() {
        // Get pinned certificates for weatherapi.com
        self.pinnedCertificates = Self.loadPinnedCertificates()
        
        // Create secure configuration
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = AppConstants.Network.requestTimeout
        config.timeoutIntervalForResource = AppConstants.Network.resourceTimeout
        config.httpMaximumConnectionsPerHost = AppConstants.Network.maxConnectionsPerHost
        // httpShouldUsePipelining deprecated in iOS 18.4 - using HTTP/2 and HTTP/3 instead
        // config.httpShouldUsePipelining = true
        config.httpShouldSetCookies = false // Disable cookies for security
        
        // Security headers
        config.httpAdditionalHeaders = [
            "User-Agent": Self.userAgent,
            "Accept": "application/json",
            "Accept-Encoding": "gzip, deflate",
            "Connection": "close"
        ]
        
        // Create session with temporary delegate, will be set after super.init()
        self.session = URLSession(configuration: config, delegate: nil, delegateQueue: nil)
        
        super.init()
        
        // Now set the delegate after super.init()
        self.session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }
    
    // MARK: - Public Interface
    
    func data(from url: URL) async throws -> (Data, URLResponse) {
        return try await session.data(from: url)
    }
    
    func data(from request: URLRequest) async throws -> (Data, URLResponse) {
        return try await session.data(for: request)
    }
    
    // MARK: - Certificate Pinning
    
    private static func loadPinnedCertificates() -> [Data] {
        var certificates: [Data] = []
        
        // Load weatherapi.com certificate from bundle
        if let certPath = Bundle.main.path(forResource: "weatherapi-com", ofType: "cer"),
           let certData = NSData(contentsOfFile: certPath) {
            certificates.append(certData as Data)
        }
        
        // Add backup certificates if available
        if let backupCertPath = Bundle.main.path(forResource: "weatherapi-com-backup", ofType: "cer"),
           let backupCertData = NSData(contentsOfFile: backupCertPath) {
            certificates.append(backupCertData as Data)
        }
        
        Logger.debug("Loaded \(certificates.count) pinned certificates", category: .network)
        return certificates
    }
    
    private static var userAgent: String {
        let appName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "ToDoWeather"
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let systemVersion = ProcessInfo.processInfo.operatingSystemVersionString
        return "\(appName)/\(appVersion) (\(systemVersion))"
    }
}

// MARK: - URLSessionDelegate

extension SecureURLSession: URLSessionDelegate {
    
    public func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        
        // Only apply certificate pinning to weatherapi.com
        guard challenge.protectionSpace.host == "api.weatherapi.com" else {
            Logger.warning("Skipping certificate pinning for non-weather API: \(challenge.protectionSpace.host)", category: .network)
            completionHandler(.performDefaultHandling, nil)
            return
        }
        
        // Check if we have pinned certificates
        guard !pinnedCertificates.isEmpty else {
            Logger.warning("No pinned certificates available, falling back to system validation", category: .network)
            completionHandler(.performDefaultHandling, nil)
            return
        }
        
        // Validate server certificate
        guard let serverTrust = challenge.protectionSpace.serverTrust else {
            Logger.error("No server trust available for certificate validation", category: .network)
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        
        // Check certificate chain
        let policy = SecPolicyCreateSSL(true, challenge.protectionSpace.host as CFString)
        var error: CFError?
        
        let isValid = SecTrustEvaluateWithError(serverTrust, &error)
        guard isValid else {
            Logger.error("Certificate evaluation failed: \(error?.localizedDescription ?? "Unknown error")", category: .network)
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        
        // Verify pinned certificate
        let serverCertificates = SecTrustCopyCertificateChain(serverTrust)
        let serverCertCount = CFArrayGetCount(serverCertificates)
        
        for i in 0..<serverCertCount {
            if let serverCert = CFArrayGetValueAtIndex(serverCertificates, i) {
                let serverCertData = SecCertificateCopyData(serverCert as! SecCertificate)
                let serverCertDataBytes = CFDataGetBytePtr(serverCertData)
                let serverCertDataLength = CFDataGetLength(serverCertData)
                let serverCertDataNS = NSData(bytes: serverCertDataBytes, length: serverCertDataLength)
                
                // Check if server certificate matches any pinned certificate
                for pinnedCert in pinnedCertificates {
                    if serverCertDataNS.isEqual(to: pinnedCert) {
                        Logger.debug("Certificate pinning successful for weatherapi.com", category: .network)
                        let credential = URLCredential(trust: serverTrust)
                        completionHandler(.useCredential, credential)
                        return
                    }
                }
            }
        }
        
        // Certificate pinning failed
        Logger.error("Certificate pinning failed - server certificate not in pinned set", category: .network)
        completionHandler(.cancelAuthenticationChallenge, nil)
    }
    
    public func urlSession(_ session: URLSession, didBecomeInvalidWithError error: Error?) {
        if let error = error {
            Logger.error(error, context: "URLSession became invalid", category: .network)
        }
    }
}

