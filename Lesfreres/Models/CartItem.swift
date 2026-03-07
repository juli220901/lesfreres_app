//
//  CartItem.swift
//  Lesfreres
//

import Foundation

struct CartItem: Identifiable, Hashable {
    let id = UUID()
    let product: Product
    var quantity: Int
    var selectedSize: String?
    var customDesign: ChainDesign?

    var displayName: String {
        if let design = customDesign, !design.name.isEmpty {
            return "\(product.name) – \(design.name)"
        }
        return product.name
    }

    var unitPrice: Double {
        product.sale ? product.saleCost : product.cost
    }

    var totalPrice: Double {
        unitPrice * Double(quantity)
    }
}
