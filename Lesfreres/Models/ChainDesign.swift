//
//  ChainDesign.swift
//  Lesfreres
//

import Foundation

struct ChainDesign: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var dots: [ChainDot]
    var closureType: ClosureType
    var inspirationAuthorId: String?

    init(name: String = "", dots: [ChainDot] = [], closureType: ClosureType = .silver, inspirationAuthorId: String? = nil) {
        self.id = UUID()
        self.name = name
        self.dots = dots
        self.closureType = closureType
        self.inspirationAuthorId = inspirationAuthorId
    }

    var length: Double {
        dots.reduce(0) { $0 + $1.bead.length }
    }
}

struct ChainDot: Identifiable, Hashable, Codable {
    let id: UUID
    var bead: Bead

    init(bead: Bead) {
        self.id = UUID()
        self.bead = bead
    }
}

enum ClosureType: String, Codable, CaseIterable, Identifiable {
    var id: String { rawValue }
    case silver
    case gold
}
