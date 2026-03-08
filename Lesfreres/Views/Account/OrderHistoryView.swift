//
//  OrderHistoryView.swift
//  Lesfreres
//

import SwiftUI

struct OrderHistoryView: View {
    @EnvironmentObject private var authStore: AuthStore
    @State private var orders: [WebOrder] = []
    @State private var isLoading = true
    @State private var chainToShare: SavedChain?
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Bestellungen laden...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if orders.isEmpty {
                ContentUnavailableView(
                    "Keine Bestellungen",
                    systemImage: "bag.circle",
                    description: Text("Du hast noch keine Bestellungen getätigt.")
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: DesignTokens.paddingMedium) {
                        ForEach(orders) { order in
                            orderCard(order)
                        }
                    }
                    .padding()
                }
            }
        }
        .brandedBackground()
        .navigationTitle("Deine Bestellungen")
        .task {
            await loadOrders()
        }
        .sheet(item: $chainToShare) { chain in
            ShareChainView(chain: chain)
                .environmentObject(authStore)
        }
    }
    
    private func orderCard(_ order: WebOrder) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.paddingSmall) {
            // Header
            HStack {
                Text(formatDate(order.timestamp))
                    .font(.custom("CourierNewPS-BoldMT", size: 15))
                Spacer()
                Text(order.processed == "yes" ? "Bearbeitet" : "In Bearbeitung")
                    .font(.custom("CourierNewPS-BoldMT", size: 12))
                    .foregroundStyle(order.processed == "yes" ? .green : .orange)
                    .textCase(.uppercase)
            }
            .padding(.bottom, DesignTokens.paddingSmall)
            
            Divider()
            
            // Items
            ForEach(Array(order.items.enumerated()), id: \.offset) { _, item in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top) {
                        Text("\(item.itemCount ?? 1)x")
                            .font(.custom("CourierNewPS-BoldMT", size: 15))
                            .foregroundStyle(.secondary)
                        Text(item.description)
                            .font(.custom("CourierNewPSMT", size: 15))
                        Spacer()
                        Text(String(format: "%.2f €", item.costItem * Double(item.itemCount ?? 1)))
                            .font(.custom("CourierNewPS-BoldMT", size: 15))
                    }
                    
                    if item.description == "Personalisierte Kette", let dots = item.allDots, !dots.isEmpty {
                        Button {
                            // Create a dummy SavedChain to pass to ShareChainView
                            let dummyChain = SavedChain(
                                id: UUID().uuidString,
                                name: "Meine Bestellung",
                                userId: authStore.currentUser?.uid ?? "",
                                dots: dots,
                                cost: item.costItem,
                                closure: item.closureType ?? "silver",
                                timestamp: nil,
                                length: dots.reduce(0) { $0 + $1.length }
                            )
                            chainToShare = dummyChain
                        } label: {
                            Text("Ansehen & Posten")
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.1), in: Capsule())
                        }
                        .padding(.top, 4)
                        .padding(.leading, 24)
                    }
                }
                .padding(.vertical, 4)
                
                if order.items.last != item {
                    Divider()
                }
            }
            
            Divider()
            
            // Footer
            VStack(spacing: 4) {
                if let voucher = order.voucher {
                    HStack {
                        Text("Gutschein (\(voucher))")
                            .foregroundStyle(.orange)
                        Spacer()
                        if let pct = order.voucherPercent {
                            Text(String(format: "-%.0f%%", pct))
                                .foregroundStyle(.orange)
                        } else if let sale = order.voucherSale {
                            Text(String(format: "-%.2f €", sale))
                                .foregroundStyle(.orange)
                        } else {
                            Text("Angewendet")
                                .foregroundStyle(.orange)
                        }
                    }
                    .font(.caption.bold())
                }
                
                let shipping = order.calculatedShippingCost
                if shipping > 0 {
                    HStack {
                        Text("Versand")
                        Spacer()
                        Text(String(format: "%.2f €", shipping))
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                
                HStack {
                    Text("Gesamtbetrag")
                        .textCase(.uppercase)
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(String(format: "%.2f €", order.calculatedTotal))
                        .font(.headline.bold())
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                .fill(Color.white.opacity(0.1))
                .background(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
        )
    }
    
    private func loadOrders() async {
        guard let userId = authStore.currentUser?.uid else {
            isLoading = false
            return
        }
        isLoading = true
        orders = await FirebaseService.shared.fetchOrders(userId: userId)
        isLoading = false
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    OrderHistoryView()
        .environmentObject(AuthStore())
}
