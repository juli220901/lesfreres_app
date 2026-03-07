//
//  ProductListView.swift
//  Lesfreres
//

import SwiftUI

struct ProductListView: View {
    @EnvironmentObject private var productStore: ProductStore
    @EnvironmentObject private var appState: AppState
    let category: String?
    let color: String?
    @State private var productToShow: Product?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: DesignTokens.paddingMedium) {
                ForEach(productStore.products(category: category, color: color)) { product in
                    Button {
                        Haptics.tap()
                        productToShow = product
                    } label: {
                        ProductCardView(product: product)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(DesignTokens.paddingMedium)
        }
        .navigationTitle(navigationTitle)
        .refreshable {
            await appState.refreshCatalog()
        }
        .sheet(item: $productToShow) { product in
            NavigationStack {
                ProductDetailView(product: product)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Schließen") { productToShow = nil }
                        }
                    }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .overlay {
            if let error = productStore.loadError {
                EmptyStateView(
                    title: "Produkte konnten nicht geladen werden",
                    message: error
                )
            } else if productStore.products(category: category, color: color).isEmpty {
                EmptyStateView(
                    title: "Keine Produkte",
                    message: "In dieser Kategorie sind aktuell keine Produkte verfügbar."
                )
            }
        }
    }

    private var navigationTitle: String {
        let parts = [category, color].compactMap { $0 }
        return parts.isEmpty ? "Shop" : parts.joined(separator: " · ")
    }
}

private struct ProductCardView: View {
    let product: Product

    var body: some View {
        HStack(spacing: 0) {
            RemoteImageView(fileName: product.image.first ?? "", storageFolder: "products")
                .frame(width: 110, height: 110)
                .clipped()
                .overlay(alignment: .trailing) {
                    Rectangle()
                        .fill(Color.brandPrimary)
                        .frame(width: 2)
                }

            VStack(alignment: .leading, spacing: 6) {
                Text(product.name)
                    .font(.custom("CourierNewPS-BoldMT", size: 17))
                if product.sale {
                    HStack(spacing: 4) {
                        Text(String(format: "%.2f €", product.cost))
                            .font(.custom("CourierNewPSMT", size: 15))
                            .strikethrough()
                            .foregroundStyle(.secondary)
                        Text(String(format: "%.2f €", product.saleCost))
                            .font(.custom("CourierNewPS-BoldMT", size: 15))
                            .foregroundStyle(.red)
                    }
                } else {
                    Text(String(format: "%.2f €", product.cost))
                        .font(.custom("CourierNewPS-BoldMT", size: 15))
                }
            }
            .padding(DesignTokens.paddingMedium)
            
            Spacer(minLength: 0)
        }
        .frame(height: 110)
        .background(Color.brandSecondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard).stroke(Color.brandPrimary, lineWidth: 2))
    }
}
