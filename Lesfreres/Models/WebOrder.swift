//
//  WebOrder.swift
//  Lesfreres
//

import Foundation

struct WebOrder: Identifiable, Hashable {
    let id: String
    let timestamp: Date?
    let processed: String?
    let items: [WebOrderItem]
    let shippingCost: Double?
    let voucher: String?
    let voucherPercent: Double?
    let voucherSale: Double?
    
    // Payment details (Stripe)
    let amountTotal: Double? // Stripe total in cents
    let stripeShippingCost: Double? // Stripe shipping in cents

    var calculatedTotal: Double {
        if let amount = amountTotal {
            return amount / 100.0
        }
        return items.reduce(0) { $0 + ($1.costItem * Double($1.itemCount ?? 1)) }
    }
    
    var calculatedShippingCost: Double {
        if let cost = shippingCost {
            return cost
        }
        if let stripeCost = stripeShippingCost {
            return stripeCost / 100.0
        }
        return 0.0
    }
}

struct WebOrderItem: Hashable {
    let description: String
    let costItem: Double
    let itemCount: Int?
    let allDots: [SavedChainDot]?
    let closureType: String?
}
