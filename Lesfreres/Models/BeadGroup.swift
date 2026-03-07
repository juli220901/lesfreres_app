//
//  BeadGroup.swift
//  Lesfreres
//

import Foundation

/// Represents a collection of beads that can be randomly placed together
struct BeadGroup: Identifiable, Codable {
    var id: String { name }
    let name: String
    let image: String
    let beads: [Bead]
}
