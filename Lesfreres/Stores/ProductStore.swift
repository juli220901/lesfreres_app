//
//  ProductStore.swift
//  Lesfreres
//

import Foundation
import Combine

@MainActor
final class ProductStore: ObservableObject {
    @Published var products: [Product] = []
    @Published var loadError: String?
    @Published var isLoading = false

    /// Set products from external source (CatalogCacheManager)
    func setProducts(_ newProducts: [Product]) {
        products = newProducts.filter { $0.active }
    }

    /// Bekannte Farbwerte in productCategories (kleingeschrieben) – werden nicht als Kategorie gezählt.
    private static let colorValuesInCategories: Set<String> = [
        "schwarz", "grau", "grün", "pink", "rot", "blau", "weiß", "orange", "türkis", "gelb", "bunt", "lila"
    ]

    /// Echte Kategorien (Editionen/Produktlinien) aus productCategories, ohne reine Farben.
    var categories: [String] {
        let all = products.flatMap { $0.productCategories }
        let filtered = all.filter { !Self.colorValuesInCategories.contains($0) }
        return Array(Set(filtered))
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    /// Einzelne Farben aus descriptionul1; Kombis wie "Weiß & Gelb" werden in "Weiß" und "Gelb" aufgeteilt.
    var colors: [String] {
        let allTokens = products.compactMap { $0.descriptionul1 }
            .flatMap { $0.split(separator: "&").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } }
        return Array(Set(allTokens))
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    func products(category: String?, color: String?) -> [Product] {
        products.filter { product in
            let matchesCategory: Bool = category == nil || product.productCategories.contains(category!)
            let productColors = Self.colors(from: product.descriptionul1)
            let matchesColor: Bool = color == nil || productColors.contains(color!)
            return matchesCategory && matchesColor
        }
    }

    /// Zerlegt descriptionul1 in Einzelfarben (z. B. "Weiß & Gelb" → ["Weiß", "Gelb"]).
    private static func colors(from descriptionul1: String?) -> [String] {
        guard let raw = descriptionul1 else { return [] }
        return raw.split(separator: "&").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }
}
