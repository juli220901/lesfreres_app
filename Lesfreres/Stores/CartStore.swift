//
//  CartStore.swift
//  Lesfreres
//

import Foundation
import Combine

@MainActor
final class CartStore: ObservableObject {
    @Published var items: [CartItem] = []
    @Published var voucherCode: String = ""
    @Published var appliedVoucherCode: String = ""
    @Published var voucherDiscountAmount: Double = 0
    @Published var voucherDiscountPercent: Double = 0
    @Published var voucherError: String?
    @Published var isValidatingVoucher = false
    
    // MARK: - Store Credit State
    @Published var storeCreditBalance: Double = 0
    @Published var useStoreCredit: Bool = false

    func add(product: Product, quantity: Int = 1, size: String? = nil, design: ChainDesign? = nil) {
        if let index = items.firstIndex(where: { $0.product.id == product.id && $0.selectedSize == size && $0.customDesign == design }) {
            items[index].quantity += quantity
        } else {
            items.append(CartItem(product: product, quantity: quantity, selectedSize: size, customDesign: design))
        }
    }

    func remove(item: CartItem) {
        items.removeAll { $0.id == item.id }
    }

    func updateQuantity(for item: CartItem, quantity: Int) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].quantity = max(1, quantity)
    }

    func updateDesign(for item: CartItem, design: ChainDesign, price: Double) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        var updatedItem = items[index]
        updatedItem.customDesign = design
        // We need to update the product's cost too since CartItem.unitPrice uses it
        let updatedProduct = Product(
            name: updatedItem.product.name,
            id: updatedItem.product.id,
            image: updatedItem.product.image,
            cost: price,
            saleCost: price,
            sale: updatedItem.product.sale,
            closure: updatedItem.product.closure,
            customize: updatedItem.product.customize,
            description1: updatedItem.product.description1,
            description2: updatedItem.product.description2,
            descriptionheader: updatedItem.product.descriptionheader,
            descriptionul1: updatedItem.product.descriptionul1,
            descriptionul2: updatedItem.product.descriptionul2,
            descriptionul3: updatedItem.product.descriptionul3,
            descriptionul4: updatedItem.product.descriptionul4,
            active: updatedItem.product.active,
            dots: updatedItem.product.dots,
            productCategories: updatedItem.product.productCategories,
            size: updatedItem.product.size
        )
        updatedItem = CartItem(product: updatedProduct, quantity: updatedItem.quantity, selectedSize: updatedItem.selectedSize, customDesign: design)
        // Note: CartItem uses a constant UUID as id in the struct definition (line 9). 
        // We might want to preserve the original ID if it's used elsewhere, but since it's a let, 
        // we can't easily modify it in the copy if it's initialized with UUID().
        // Let's re-check the CartItem definition.
        items[index] = updatedItem
    }

    func clear() {
        items.removeAll()
        removeVoucher()
    }
    
    // MARK: - Voucher Functions
    
    func applyVoucher() async {
        let code = voucherCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !code.isEmpty else {
            voucherError = "Bitte geben Sie einen Gutscheincode ein."
            return
        }
        
        isValidatingVoucher = true
        voucherError = nil
        
        // Use FirebaseService to validate voucher directly from Firestore
        let result = await FirebaseService.shared.validateVoucher(code: code)
        
        if result.valid {
            appliedVoucherCode = code
            voucherDiscountAmount = result.discountAmount
            voucherDiscountPercent = result.discountPercent
            voucherCode = ""
        } else {
            voucherError = result.message ?? "Ungültiger Gutscheincode."
        }
        
        isValidatingVoucher = false
    }
    
    func removeVoucher() {
        voucherCode = ""
        appliedVoucherCode = ""
        voucherDiscountAmount = 0
        voucherDiscountPercent = 0
        voucherError = nil
    }
    
    // MARK: - Store Credit Functions
    
    func fetchStoreCreditBalance(userId: String) async {
        let balance = await FirebaseService.shared.fetchStoreCredits(userId: userId)
        storeCreditBalance = balance
        if balance == 0 {
            useStoreCredit = false
        }
    }

    // MARK: - Computed Properties
    
    var subtotal: Double {
        items.reduce(0) { $0 + $1.totalPrice }
    }
    
    var totalQuantity: Int {
        items.reduce(0) { $0 + $1.quantity }
    }
    
    var discountAmount: Double {
        if voucherDiscountAmount > 0 {
            return voucherDiscountAmount
        } else if voucherDiscountPercent > 0 {
            return subtotal * (voucherDiscountPercent / 100)
        }
        return 0
    }
    
    var appliedStoreCredit: Double {
        guard useStoreCredit, storeCreditBalance > 0 else { return 0 }
        // Apply store credit against the full total including shipping,
        // so credits can also cover the shipping cost.
        let totalWithShipping = max(0, subtotal - discountAmount + shippingCost)
        return min(storeCreditBalance, totalWithShipping)
    }

    var shippingCost: Double {
        // Free shipping threshold is always checked against the raw subtotal
        // (before voucher or store credit), so discounts can't accidentally waive shipping.
        return subtotal > 0 && subtotal < 30 ? 4.99 : 0
    }

    var total: Double {
        max(0, subtotal - discountAmount - appliedStoreCredit + shippingCost)
    }
}
