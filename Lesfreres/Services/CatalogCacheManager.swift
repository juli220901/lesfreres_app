//
//  CatalogCacheManager.swift
//  Lesfreres
//
//  Manages loading and caching of product/bead catalog data from Firebase.
//  Uses a version number to avoid unnecessary re-fetches.
//

import Foundation
import Combine

@MainActor
final class CatalogCacheManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var beads: [Bead] = []
    @Published var beadGroups: [BeadGroup] = []
    @Published var isLoading = false
    @Published var isLoaded = false
    
    private let firebase = FirebaseService.shared
    
    // MARK: - UserDefaults Keys
    private enum CacheKeys {
        static let catalogVersion = "catalog_cached_version"
        static let products = "catalog_cached_products"
        static let beads = "catalog_cached_beads"
        static let beadGroups = "catalog_cached_beadGroups"
    }
    
    // MARK: - Public API
    
    /// Load catalog: check version, use cache if fresh, fetch from Firebase if stale
    func loadCatalog() async {
        isLoading = true
        defer {
            isLoading = false
            isLoaded = true
        }
        
        // 1. Check remote catalog version
        let remoteVersion = await firebase.fetchCatalogVersion()
        let cachedVersion = UserDefaults.standard.integer(forKey: CacheKeys.catalogVersion)
        
        // 2. If versions match and we have cached data, use cache
        if let remoteVersion, remoteVersion == cachedVersion, cachedVersion > 0 {
            if loadFromCache() {
                print("📦 Catalog loaded from cache (version \(cachedVersion))")
                return
            }
        }
        
        // 3. Fetch from Firebase
        if let remoteVersion {
            let fetchedProducts = await firebase.fetchProducts()
            let fetchedBeads = await firebase.fetchBeads()
            let fetchedBeadGroups = await firebase.fetchBeadGroups()
            
            if !fetchedProducts.isEmpty || !fetchedBeads.isEmpty {
                products = fetchedProducts
                beads = fetchedBeads
                beadGroups = fetchedBeadGroups
                
                // Save to cache
                saveToCache(version: remoteVersion)
                print("🔄 Catalog fetched from Firebase (version \(remoteVersion))")
                return
            }
        }
        
        // 4. Try cache even if version check failed (offline scenario)
        if loadFromCache() {
            print("📦 Catalog loaded from cache (offline fallback)")
            return
        }
        
        // 5. Last resort: load from bundled JSON
        loadFromBundledJSON()
        print("📁 Catalog loaded from bundled JSON (fallback)")
    }
    
    /// Force refresh from Firebase, ignoring cache
    func forceRefresh() async {
        isLoading = true
        defer {
            isLoading = false
        }
        
        let remoteVersion = await firebase.fetchCatalogVersion()
        let fetchedProducts = await firebase.fetchProducts()
        let fetchedBeads = await firebase.fetchBeads()
        let fetchedBeadGroups = await firebase.fetchBeadGroups()
        
        if !fetchedProducts.isEmpty || !fetchedBeads.isEmpty {
            products = fetchedProducts
            beads = fetchedBeads
            beadGroups = fetchedBeadGroups
            
            if let remoteVersion {
                saveToCache(version: remoteVersion)
            }
            print("🔄 Catalog force-refreshed from Firebase")
        }
    }
    
    // MARK: - Cache (UserDefaults + JSON)
    
    private func saveToCache(version: Int) {
        let encoder = JSONEncoder()
        
        if let productsData = try? encoder.encode(products) {
            UserDefaults.standard.set(productsData, forKey: CacheKeys.products)
        }
        if let beadsData = try? encoder.encode(beads) {
            UserDefaults.standard.set(beadsData, forKey: CacheKeys.beads)
        }
        if let groupsData = try? encoder.encode(beadGroups) {
            UserDefaults.standard.set(groupsData, forKey: CacheKeys.beadGroups)
        }
        UserDefaults.standard.set(version, forKey: CacheKeys.catalogVersion)
    }
    
    /// Returns true if cache was loaded successfully
    @discardableResult
    private func loadFromCache() -> Bool {
        let decoder = JSONDecoder()
        
        guard let productsData = UserDefaults.standard.data(forKey: CacheKeys.products),
              let beadsData = UserDefaults.standard.data(forKey: CacheKeys.beads) else {
            return false
        }
        
        do {
            products = try decoder.decode([Product].self, from: productsData)
            beads = try decoder.decode([Bead].self, from: beadsData)
            
            if let groupsData = UserDefaults.standard.data(forKey: CacheKeys.beadGroups) {
                beadGroups = try decoder.decode([BeadGroup].self, from: groupsData)
            }
            
            return !products.isEmpty || !beads.isEmpty
        } catch {
            print("Cache decode error: \(error)")
            return false
        }
    }
    
    // MARK: - Bundled JSON Fallback
    
    private func loadFromBundledJSON() {
        do {
            products = try DataLoader.loadProducts()
        } catch {
            print("Bundled products load error: \(error)")
        }
        
        do {
            beads = try DataLoader.loadBeads()
        } catch {
            print("Bundled beads load error: \(error)")
        }
        
        do {
            beadGroups = try DataLoader.loadBeadGroups()
        } catch {
            print("Bundled bead groups load error: \(error)")
        }
    }
}
