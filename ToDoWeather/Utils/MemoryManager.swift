import Foundation
import OSLog

/// Manages memory pressure monitoring and cleanup
@MainActor
public class MemoryManager: ObservableObject, @unchecked Sendable {
    static let shared = MemoryManager()
    
    @Published var memoryPressureLevel: MemoryPressureLevel = .normal
    @Published var memoryUsage: MemoryUsage = MemoryUsage()
    
    private var memoryPressureSource: DispatchSourceMemoryPressure?
    private var cleanupTimer: Timer?
    
    private init() {
        setupMemoryPressureMonitoring()
        startPeriodicCleanup()
    }
    
    // MARK: - Memory Pressure Monitoring
    
    private func setupMemoryPressureMonitoring() {
        memoryPressureSource = DispatchSource.makeMemoryPressureSource(eventMask: .all, queue: .main)
        
        memoryPressureSource?.setEventHandler { [weak self] in
            guard let self = self else { return }
            
            let event = self.memoryPressureSource?.mask ?? []
            
            if event.contains(.warning) {
                self.handleMemoryPressure(.warning)
            } else if event.contains(.critical) {
                self.handleMemoryPressure(.critical)
            } else {
                self.handleMemoryPressure(.normal)
            }
        }
        
        memoryPressureSource?.resume()
        Logger.info("Memory pressure monitoring started", category: .ui)
    }
    
    private func handleMemoryPressure(_ level: MemoryPressureLevel) {
        memoryPressureLevel = level
        
        switch level {
        case .normal:
            Logger.debug("Memory pressure: Normal", category: .ui)
        case .warning:
            Logger.warning("Memory pressure: Warning - performing cleanup", category: .ui)
            Task {
                await performMemoryCleanup()
            }
        case .critical:
            Logger.error("Memory pressure: Critical - performing aggressive cleanup", category: .ui)
            Task {
                await performAggressiveMemoryCleanup()
            }
        }
    }
    
    // MARK: - Memory Cleanup
    
    private func performMemoryCleanup() async {
        // Clear image cache
        ImageCacheManager.shared.clearCache()
        
        // Clear URL cache
        URLCache.shared.removeAllCachedResponses()
        
        // Force garbage collection
        autoreleasepool {
            // This helps release temporary objects
        }
        
        Logger.info("Memory cleanup completed", category: .ui)
    }
    
    private func performAggressiveMemoryCleanup() async {
        // Perform all normal cleanup
        await performMemoryCleanup()
        
        // Additional aggressive cleanup
        // Clear any cached data
        UserDefaults.standard.removeObject(forKey: "cached_weather_data")
        
        // Log memory usage
        logMemoryUsage()
        
        Logger.warning("Aggressive memory cleanup completed", category: .ui)
    }
    
    private func startPeriodicCleanup() {
        // Perform cleanup every 5 minutes
        cleanupTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.performMemoryCleanup()
            }
        }
    }
    
    // MARK: - Memory Usage Monitoring
    
    private func logMemoryUsage() {
        let usage = getCurrentMemoryUsage()
        memoryUsage = usage
        
        Logger.info("Memory Usage - Used: \(usage.usedMB)MB, Available: \(usage.availableMB)MB, Total: \(usage.totalMB)MB", category: .ui)
    }
    
    private func getCurrentMemoryUsage() -> MemoryUsage {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_,
                         task_flavor_t(MACH_TASK_BASIC_INFO),
                         $0,
                         &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            let usedBytes = info.resident_size
            let totalBytes = ProcessInfo.processInfo.physicalMemory
            let availableBytes = totalBytes - usedBytes
            
            return MemoryUsage(
                usedBytes: usedBytes,
                totalBytes: totalBytes,
                availableBytes: availableBytes
            )
        }
        
        return MemoryUsage()
    }
    
    // MARK: - Public Interface
    
    func forceCleanup() async {
        await performMemoryCleanup()
    }
    
    func getMemoryStats() -> MemoryUsage {
        return getCurrentMemoryUsage()
    }
    
    deinit {
        memoryPressureSource?.cancel()
        // Timer will be automatically invalidated when the object is deallocated
        // No need to manually invalidate in deinit due to concurrency constraints
    }
}

// MARK: - Supporting Types

enum MemoryPressureLevel {
    case normal
    case warning
    case critical
}

struct MemoryUsage {
    let usedBytes: UInt64
    let totalBytes: UInt64
    let availableBytes: UInt64
    
    init(usedBytes: UInt64 = 0, totalBytes: UInt64 = 0, availableBytes: UInt64 = 0) {
        self.usedBytes = usedBytes
        self.totalBytes = totalBytes
        self.availableBytes = availableBytes
    }
    
    var usedMB: Int {
        Int(usedBytes / 1024 / 1024)
    }
    
    var totalMB: Int {
        Int(totalBytes / 1024 / 1024)
    }
    
    var availableMB: Int {
        Int(availableBytes / 1024 / 1024)
    }
    
    var usagePercentage: Double {
        guard totalBytes > 0 else { return 0 }
        return Double(usedBytes) / Double(totalBytes) * 100
    }
}
