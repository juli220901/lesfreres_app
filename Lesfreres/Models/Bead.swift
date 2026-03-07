//
//  Bead.swift
//  Lesfreres
//

import Foundation

struct Bead: Identifiable, Codable, Hashable {
    var id: String { name }
    let length: Double
    let special: String
    let name: String
    let image: String
    let imageEditor: String
    let cost: Double
    let sizeX: Double
    let sizeY: Double
    let active: Bool
    let gruppe: [String]
    let order: Int
    let categories: [String]
}
