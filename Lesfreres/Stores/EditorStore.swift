//
//  EditorStore.swift
//  Lesfreres
//

import Foundation
import Combine

@MainActor
final class EditorStore: ObservableObject {
    @Published var beads: [Bead] = []
    @Published var beadGroups: [BeadGroup] = []
    @Published var selectedCategory: String?
    @Published var chainDesign = ChainDesign()
    @Published var isDeleteMode = false
    @Published var insertCount = 1
    @Published var zoomScale: Double = 0.9
    @Published var loadError: String?
    @Published var isLoading = false
    @Published var lastAddedBeadID: UUID?

    /// Set beads from external source (CatalogCacheManager)
    func setBeads(_ newBeads: [Bead]) {
        beads = newBeads.filter { $0.active }.sorted { $0.order < $1.order }
    }
    
    /// Set bead groups from external source (CatalogCacheManager)
    func setBeadGroups(_ newGroups: [BeadGroup]) {
        beadGroups = newGroups
    }

    var categories: [String] {
        var cats = Array(Set(beads.flatMap { $0.categories }))
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        // Add "Gruppen" category if groups are available
        if !beadGroups.isEmpty {
            cats.append("Gruppen")
        }
        return cats
    }

    func beads(in category: String?) -> [Bead] {
        guard let category else { return beads }
        return beads.filter { $0.categories.contains(category) }
    }

    func add(bead: Bead) {
        guard insertCount > 0 else { return }
        // Create new ChainDot for each - don't use Array(repeating:) as it copies the same UUID!
        let additions = (0..<insertCount).map { _ in ChainDot(bead: bead) }
        chainDesign.dots.append(contentsOf: additions)
        lastAddedBeadID = additions.last?.id
    }

    /// Insert a bead at a specific index in the chain (clamped).
    func insert(bead: Bead, at index: Int) {
        guard insertCount > 0 else { return }
        let clamped = max(0, min(index, chainDesign.dots.count))
        // Create new ChainDot for each - don't use Array(repeating:) as it copies the same UUID!
        let additions = (0..<insertCount).map { _ in ChainDot(bead: bead) }
        chainDesign.dots.insert(contentsOf: additions, at: clamped)
        lastAddedBeadID = additions.last?.id
    }

    func remove(dot: ChainDot) {
        chainDesign.dots.removeAll { $0.id == dot.id }
    }

    /// Entfernt alle Perlen aus der Kette
    func clearChain() {
        chainDesign.dots.removeAll()
    }

    /// Add random beads from the given group (one random bead per insertCount)
    func addRandomBead(from group: BeadGroup) {
        guard insertCount > 0, !group.beads.isEmpty else { return }
        // Pick a random bead for each insertion
        let additions = (0..<insertCount).compactMap { _ -> ChainDot? in
            guard let randomBead = group.beads.randomElement() else { return nil }
            return ChainDot(bead: randomBead)
        }
        chainDesign.dots.append(contentsOf: additions)
        lastAddedBeadID = additions.last?.id
    }

    /// Insert random beads from the given group at a specific index (one random bead per insertCount)
    func insertRandomBead(from group: BeadGroup, at index: Int) {
        guard insertCount > 0, !group.beads.isEmpty else { return }
        let clamped = max(0, min(index, chainDesign.dots.count))
        // Pick a random bead for each insertion
        let additions = (0..<insertCount).compactMap { _ -> ChainDot? in
            guard let randomBead = group.beads.randomElement() else { return nil }
            return ChainDot(bead: randomBead)
        }
        chainDesign.dots.insert(contentsOf: additions, at: clamped)
        lastAddedBeadID = additions.last?.id
    }

    var priceEstimate: Double {
        let dotsCost = chainDesign.dots.reduce(0) { $0 + $1.bead.cost }
        let length = chainDesign.length
        
        // Base price based on chain length (in cm) - matching website logic
        let baseCost: Double
        switch length {
        case ...4:
            baseCost = 4
        case ...6:
            baseCost = 6
        case ...7:
            baseCost = 16
        case ...8:
            baseCost = 18
        case ...15:
            baseCost = 19
        case ...16:
            baseCost = 21
        case ...18:
            baseCost = 22
        case ...20:
            baseCost = 25
        case ...26:
            baseCost = 29
        case ...29:
            baseCost = 31
        case ...31:
            baseCost = 32
        case ...35:
            baseCost = 33
        default:
            baseCost = 36
        }
        
        return ((baseCost + dotsCost) * 100).rounded() / 100
    }
}
