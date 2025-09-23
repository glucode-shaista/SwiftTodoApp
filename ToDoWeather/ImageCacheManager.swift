//
//  ImageCacheManager.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI
import Foundation

/// Manages image caching for weather icons to improve performance
class ImageCacheManager: ObservableObject, @unchecked Sendable {
    static let shared = ImageCacheManager()
    
    private let cache = NSCache<NSString, UIImage>()
    private let urlSession: URLSession
    
    private init() {
        // Configure cache limits
        cache.countLimit = AppConstants.Network.imageCacheCountLimit
        cache.totalCostLimit = AppConstants.Network.imageCacheMemoryLimit
        
        // Configure URL session with caching and security
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(
            memoryCapacity: AppConstants.Network.urlCacheMemoryLimit,
            diskCapacity: AppConstants.Network.urlCacheDiskLimit,
            diskPath: "weather_images"
        )
        config.timeoutIntervalForRequest = AppConstants.Network.requestTimeout
        config.timeoutIntervalForResource = AppConstants.Network.resourceTimeout
        config.httpMaximumConnectionsPerHost = AppConstants.Network.maxConnectionsPerHost
        
        // Use secure URLSession for image loading
        urlSession = URLSession(configuration: config)
    }
    
    /// Loads an image from cache or network
    func loadImage(from url: URL) async -> UIImage? {
        let key = NSString(string: url.absoluteString)
        
        // Check cache first
        if let cachedImage = cache.object(forKey: key) {
            Logger.debug("Image loaded from cache: \(url.lastPathComponent)", category: .ui)
            return cachedImage
        }
        
        // Load from network
        do {
            let (data, _) = try await urlSession.data(from: url)
            if let image = UIImage(data: data) {
                // Store in cache
                cache.setObject(image, forKey: key)
                Logger.debug("Image loaded from network and cached: \(url.lastPathComponent)", category: .ui)
                return image
            }
        } catch {
            Logger.error(error, context: "Failed to load image: \(url.absoluteString)", category: .ui)
        }
        
        return nil
    }
    
    /// Clears the image cache
    func clearCache() {
        cache.removeAllObjects()
        urlSession.configuration.urlCache?.removeAllCachedResponses()
        Logger.info("Image cache cleared", category: .ui)
    }
    
    /// Gets cache statistics
    func getCacheStats() -> (count: Int, memoryUsage: Int) {
        let count = cache.countLimit
        let memoryUsage = cache.totalCostLimit
        return (count: count, memoryUsage: memoryUsage)
    }
}

/// A SwiftUI view that displays cached images
struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL?
    let content: (Image) -> Content
    let placeholder: () -> Placeholder
    
    @StateObject private var cacheManager = ImageCacheManager.shared
    @State private var image: UIImage?
    @State private var isLoading = true
    
    init(
        url: URL?,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }
    
    var body: some View {
        Group {
            if let image = image {
                content(Image(uiImage: image))
            } else if isLoading {
                placeholder()
            } else {
                placeholder()
            }
        }
        .task {
            await loadImage()
        }
    }
    
    private func loadImage() async {
        guard let url = url else {
            isLoading = false
            return
        }
        
        isLoading = true
        let loadedImage = await cacheManager.loadImage(from: url)
        image = loadedImage
        isLoading = false
    }
}

// MARK: - Convenience Initializers
extension CachedAsyncImage where Content == Image, Placeholder == ProgressView<EmptyView, EmptyView> {
    init(url: URL?) {
        self.init(
            url: url,
            content: { $0 },
            placeholder: { ProgressView() }
        )
    }
}
