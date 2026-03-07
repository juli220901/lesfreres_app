//
//  AppState.swift
//  Lesfreres
//
//  Created by Cursor on 02.02.26.
//

import SwiftUI
import Combine

final class AppState: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var productStore = ProductStore()
    @Published var cartStore = CartStore()
    @Published var editorStore = EditorStore()
    @Published var settingsStore = AppSettingsStore()
    @Published var authStore = AuthStore()
    @Published var catalogManager = CatalogCacheManager()
    
    /// True once catalog data + priority images are loaded
    @Published var isFullyLoaded = false
    
    /// Load catalog from Firebase (or cache/fallback), pipe into stores, and preload images
    @MainActor
    func loadCatalog() async {
        productStore.isLoading = true
        editorStore.isLoading = true
        
        await catalogManager.loadCatalog()
        
        productStore.setProducts(catalogManager.products)
        editorStore.setBeads(catalogManager.beads)
        editorStore.setBeadGroups(catalogManager.beadGroups)
        
        productStore.isLoading = false
        editorStore.isLoading = false
        
        // Phase 1: Preload images visible on the first screens (product thumbnails)
        // Splash stays up until these are done
        let beads = catalogManager.beads
        let products = catalogManager.products
        let beadGroups = catalogManager.beadGroups
        
        let priorityImages = Self.priorityImages(products: products, beads: beads)
        await RemoteImageCache.shared.preloadImages(priorityImages)
        
        // Dismiss splash – first-visible images are ready
        isFullyLoaded = true
        
        // Phase 2: Preload remaining images in the background (beads, extra product images, groups)
        let remainingImages = Self.remainingImages(beads: beads, products: products, beadGroups: beadGroups)
        Task.detached(priority: .utility) {
            print("🖼️ Preloading \(remainingImages.count) remaining images in background...")
            await RemoteImageCache.shared.preloadImages(remainingImages)
            print("🖼️ All remaining images preloaded ✅")
        }
    }
    
    /// Force refresh catalog from Firebase
    @MainActor
    func refreshCatalog() async {
        productStore.isLoading = true
        editorStore.isLoading = true
        
        await catalogManager.forceRefresh()
        
        productStore.setProducts(catalogManager.products)
        editorStore.setBeads(catalogManager.beads)
        editorStore.setBeadGroups(catalogManager.beadGroups)
        
        productStore.isLoading = false
        editorStore.isLoading = false
    }
    
    // MARK: - Image Preloading (two phases)
    
    /// Priority images: what the user sees first (product thumbnails + first beads in editor)
    private static func priorityImages(products: [Product], beads: [Bead]) -> [(folder: String, fileName: String)] {
        var items: [(folder: String, fileName: String)] = []
        
        // Product list thumbnails (first image per product)
        for product in products {
            if let first = product.image.first {
                items.append((folder: "products", fileName: first))
            }
        }
        
        // First 30 bead editor images (visible when opening editor)
        for bead in beads.prefix(30) {
            items.append((folder: "beads", fileName: bead.imageEditor))
        }
        
        // Closure images (always visible in editor)
        items.append((folder: "closer", fileName: "GoldClose.png"))
        items.append((folder: "closer", fileName: "SilverClose.png"))
        
        return items
    }
    
    /// Remaining images: everything else (beads, extra product images, bead groups)
    private static func remainingImages(beads: [Bead], products: [Product], beadGroups: [BeadGroup]) -> [(folder: String, fileName: String)] {
        var items: [(folder: String, fileName: String)] = []
        
        // All bead images (chain + editor)
        for bead in beads {
            items.append((folder: "beads", fileName: bead.image))
            if bead.imageEditor != bead.image {
                items.append((folder: "beads", fileName: bead.imageEditor))
            }
        }
        
        // Additional product images (skip first, already loaded in priority phase)
        for product in products {
            for img in product.image.dropFirst() {
                items.append((folder: "products", fileName: img))
            }
        }
        
        // Bead group images
        for group in beadGroups {
            items.append((folder: "beadGroups", fileName: group.image))
        }
        
        return items
    }
}
