//
//  Product.swift
//  Lesfreres
//

import Foundation

struct Product: Identifiable, Codable, Hashable {
    let name: String
    let id: Double
    let image: [String]
    let cost: Double
    let saleCost: Double
    let sale: Bool
    let closure: String?
    let customize: Bool
    let description1: String?
    let description2: String?
    let descriptionheader: String?
    let descriptionul1: String?
    let descriptionul2: String?
    let descriptionul3: String?
    let descriptionul4: String?
    let active: Bool
    let dots: [ProductDot]
    let productCategories: [String]
    let size: [ProductSize]?
}

struct ProductDot: Codable, Hashable {
    let cost: Double?
    let image: String?
    let sizeY: Double?
    let sizeX: Double?
    let length: Double?
}

struct ProductSize: Codable, Hashable {
    let value: String
    let active: Bool
}
