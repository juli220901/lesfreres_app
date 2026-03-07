//
//  RemoteImageView.swift
//  Lesfreres
//
//  Displays images from the web server via direct URLs.
//  Constructs the full URL from a folder + filename,
//  downloads the image, and caches it in memory (NSCache).
//

import SwiftUI

struct RemoteImageView: View {
    let fileName: String
    let storageFolder: String
    
    @State private var uiImage: UIImage?
    @State private var isLoading = true
    
    /// Base URL for all images on the web server
    private static let baseURL = "https://www.lesfreres.de/images"
    
    /// Map storageFolder to the web server path segment
    private var webPath: String? {
        switch storageFolder {
        case "products":
            return "produkte"
        case "beads":
            return "perlen"
        case "beadGroups":
            return "perlen/gruppen"
        case "closer":
            return "perlen/closer"
        default:
            return nil
        }
    }
    
    /// Direct download URL — no Firebase SDK call needed
    private var directURL: URL? {
        guard let webPath else { return nil }
        return URL(string: "\(Self.baseURL)/\(webPath)/\(fileName)")
    }
    
    var body: some View {
        Group {
            if let uiImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else if isLoading {
                ProgressView()
            } else {
                fallbackImage
            }
        }
        .task(id: fileName) {
            await loadImage()
        }
    }
    
    private var fallbackImage: some View {
        // Try loading from local bundle as fallback
        ImageLoader.loadImage(named: fileName, subdirectory: localSubdirectory)
            .resizable()
            .scaledToFit()
    }
    
    /// Map storage folder to local bundle subdirectory for fallback
    private var localSubdirectory: String? {
        switch storageFolder {
        case "products":
            return "Resources/images/produkte"
        case "beads":
            return "Resources/images/perlen"
        case "beadGroups":
            return "Resources/images/perlen/gruppen"
        case "closer":
            return "Resources/images/perlen/closer"
        default:
            return nil
        }
    }
    
    private func loadImage() async {
        let cacheKey = "\(storageFolder)/\(fileName)"
        
        // 1. Check in-memory image cache first (instant, no network)
        if let cached = RemoteImageCache.shared.image(forKey: cacheKey) {
            uiImage = cached
            isLoading = false
            return
        }
        
        // 2. Download directly from web server (single request, no URL resolution needed)
        if let url = directURL {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let downloaded = UIImage(data: data) {
                    RemoteImageCache.shared.setImage(downloaded, forKey: cacheKey)
                    uiImage = downloaded
                    isLoading = false
                    return
                }
            } catch {
                print("Image download error for \(cacheKey): \(error.localizedDescription)")
            }
        }
        
        isLoading = false
    }
}

// MARK: - In-Memory Image Cache (NSCache – auto-evicts under memory pressure)

final class RemoteImageCache: @unchecked Sendable {
    static let shared = RemoteImageCache()
    private init() {}
    
    // NSCache is thread-safe internally
    private let cache = NSCache<NSString, UIImage>()
    
    func image(forKey key: String) -> UIImage? {
        cache.object(forKey: key as NSString)
    }
    
    func setImage(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
    
    /// Preload a batch of images into the cache via direct web server URLs.
    /// Downloads happen concurrently; already-cached images are skipped.
    func preloadImages(_ items: [(folder: String, fileName: String)]) async {
        let baseURL = "https://www.lesfreres.de/images"
        
        await withTaskGroup(of: Void.self) { group in
            for item in items {
                let cacheKey = "\(item.folder)/\(item.fileName)"
                
                // Skip if already cached
                guard image(forKey: cacheKey) == nil else { continue }
                
                // Map folder to web path
                let webPath: String
                switch item.folder {
                case "products": webPath = "produkte"
                case "beads": webPath = "perlen"
                case "beadGroups": webPath = "perlen/gruppen"
                case "closer": webPath = "perlen/closer"
                default: continue
                }
                
                guard let url = URL(string: "\(baseURL)/\(webPath)/\(item.fileName)") else { continue }
                
                group.addTask {
                    do {
                        let (data, _) = try await URLSession.shared.data(from: url)
                        if let downloaded = UIImage(data: data) {
                            self.setImage(downloaded, forKey: cacheKey)
                        }
                    } catch {
                        // Silently skip failed preloads – they'll load on demand later
                    }
                }
            }
        }
    }
}
