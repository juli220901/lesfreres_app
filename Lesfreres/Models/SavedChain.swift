//
//  SavedChain.swift
//  Lesfreres
//

import Foundation

/// Model for saved chain from Firestore (matches website data structure)
struct SavedChain: Identifiable, Codable {
    let id: String
    let name: String
    let userId: String
    let dots: [SavedChainDot]
    let cost: Double
    let closure: String
    let timestamp: String?
    let length: Double?
    
    /// Calculates the price dynamically based on chain length and dot costs
    /// Falls back to stored cost if calculation results in 0
    var calculatedCost: Double {
        let dotsCost = dots.reduce(0) { $0 + $1.cost }
        let chainLength = dots.reduce(0) { $0 + $1.length }
        
        // Base price based on chain length (in cm) - matching website/editor logic
        let baseCost: Double
        switch chainLength {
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
        
        let calculated = baseCost + dotsCost
        // If calculation fails (no dots), use stored cost
        return calculated > 0 ? calculated : cost
    }
}

/// Dot/bead in a saved chain
struct SavedChainDot: Codable, Hashable {
    let image: String
    let length: Double
    let cost: Double
    let sizeX: Double
    let sizeY: Double
}

