//
//  CartView.swift
//  Lesfreres
//

import SwiftUI
import StripePaymentSheet

struct CartView: View {
    @EnvironmentObject private var cartStore: CartStore
    @EnvironmentObject private var editorStore: EditorStore
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @EnvironmentObject private var authStore: AuthStore
    @State private var paymentSheet: PaymentSheet?
    @State private var paymentSheetConfig: PaymentSheetConfig?
    @State private var isLoading = false
    @State private var isSavingOrder = false
    @State private var errorMessage: String?
    @State private var showEditorForItem: CartItem?
    @State private var productToShow: Product?
    @State private var showPurchaseSuccessful = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                if cartStore.items.isEmpty {
                    EmptyStateView(title: "Warenkorb leer", message: "Füge Produkte hinzu, um zu starten.")
                } else {
                    List {
                        ForEach(cartStore.items) { item in
                            cartItemRow(item: item)
                        }
                        .onDelete { offsets in
                            offsets.map { cartStore.items[$0] }.forEach(cartStore.remove)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)

                    VStack(spacing: DesignTokens.paddingSmall) {
                        // Voucher input or applied voucher
                        if cartStore.appliedVoucherCode.isEmpty {
                            HStack {
                                TextField("Gutscheincode", text: $cartStore.voucherCode)
                                    .textInputAutocapitalization(.never)
                                    .textFieldStyle(.roundedBorder)
                                
                                Button {
                                    Task { await cartStore.applyVoucher() }
                                } label: {
                                    if cartStore.isValidatingVoucher {
                                        ProgressView()
                                            .frame(width: 60)
                                    } else {
                                        Text("Einlösen")
                                    }
                                }
                                .buttonStyle(.bordered)
                                .disabled(cartStore.voucherCode.isEmpty || cartStore.isValidatingVoucher)
                            }
                            
                            if let error = cartStore.voucherError {
                                Text(error)
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                        } else {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                Text("Gutschein: \(cartStore.appliedVoucherCode)")
                                    .font(.subheadline)
                                Spacer()
                                Button("Entfernen") {
                                    cartStore.removeVoucher()
                                }
                                .font(.caption)
                                .foregroundStyle(.red)
                            }
                        }
                        
                        // Store Credit Toggle
                        if cartStore.storeCreditBalance > 0 {
                            Toggle(isOn: $cartStore.useStoreCredit) {
                                HStack {
                                    Text("Store Credit anwenden")
                                    Spacer()
                                    Text(String(format: "%.2f €", cartStore.storeCreditBalance))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .tint(.black)
                        }
                        
                        HStack {
                            Text("Zwischensumme")
                            Spacer()
                            Text(String(format: "%.2f €", cartStore.subtotal))
                        }
                        
                        // Discount row (if applicable)
                        if cartStore.discountAmount > 0 {
                            HStack {
                                Text("Voucher Rabatt")
                                    .foregroundStyle(.green)
                                Spacer()
                                Text(String(format: "-%.2f €", cartStore.discountAmount))
                                    .foregroundStyle(.green)
                            }
                        }
                        
                        if cartStore.appliedStoreCredit > 0 {
                            HStack {
                                Text("Store Credit Rabatt")
                                    .foregroundStyle(.green)
                                Spacer()
                                Text(String(format: "-%.2f €", cartStore.appliedStoreCredit))
                                    .foregroundStyle(.green)
                            }
                        }
                        
                        HStack {
                            Text("Versand")
                            Spacer()
                            Text(cartStore.shippingCost == 0 ? "Gratis" : String(format: "%.2f €", cartStore.shippingCost))
                        }
                        HStack {
                            Text("Gesamt")
                                .font(.headline)
                            Spacer()
                            Text(String(format: "%.2f €", cartStore.total))
                                .font(.headline)
                        }
                    }
                    .padding(DesignTokens.paddingMedium)
                    .background(
                        RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                            .fill(Color.white.opacity(0.1))
                            .background(.ultraThinMaterial)
                    )
                    .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard).stroke(Color.primary.opacity(0.1), lineWidth: 0.5))
                    .padding(.horizontal)

                    Button {
                        Haptics.tap()
                        Task { await startCheckout() }
                    } label: {
                        Text("Bezahlen")
                            .font(.custom("CourierNewPS-BoldMT", size: 17))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(cartStore.items.isEmpty || isLoading)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
            }
            .navigationTitle("Warenkorb")
            .brandedBackground()
            .overlay {
                if isLoading {
                    ZStack {
                        Color.black.opacity(0.3).ignoresSafeArea()
                        VStack(spacing: 12) {
                            ProgressView()
                                .scaleEffect(1.2)
                            Text(isSavingOrder ? "Bestellung wird gespeichert..." : "Checkout wird vorbereitet...")
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                        }
                        .padding(24)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
            .alert("Checkout fehlgeschlagen", isPresented: Binding(
                get: { errorMessage != nil },
                set: { _ in errorMessage = nil }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
            .sheet(item: $showEditorForItem) { item in
                NavigationStack {
                    EditorView(editingItem: item)
                        .toolbar {
                            Button("Fertig") { showEditorForItem = nil }
                        }
                }
                .onAppear {
                    editorStore.chainDesign = item.customDesign ?? ChainDesign()
                }
                .onDisappear {
                    // Update the item in the cart when the editor is closed (including swipe down)
                    cartStore.updateDesign(for: item, design: editorStore.chainDesign, price: editorStore.priceEstimate)
                }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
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
            .navigationDestination(isPresented: $showPurchaseSuccessful) {
                PurchaseSuccessfulView()
            }
            .task {
                if let userId = authStore.currentUser?.uid {
                    await cartStore.fetchStoreCreditBalance(userId: userId)
                }
            }
        }
    }

    @ViewBuilder
    private func cartItemRow(item: CartItem) -> some View {
        let hasCustomDesign = item.customDesign != nil
        HStack(spacing: 12) {
            if hasCustomDesign {
                Button {
                    Haptics.tap()
                    editorStore.chainDesign = item.customDesign ?? ChainDesign()
                    showEditorForItem = item
                } label: {
                    HStack(spacing: DesignTokens.paddingSmall) {
                        cartItemImage(item: item)
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusImage))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.displayName)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            HStack(spacing: 8) {
                                Text(String(format: "%.2f €", item.totalPrice))
                                if let design = item.customDesign {
                                    Text("•")
                                    Text(String(format: "%.1f cm", design.length))
                                }
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    Haptics.tap()
                    productToShow = item.product
                } label: {
                    HStack(spacing: DesignTokens.paddingSmall) {
                        cartItemImage(item: item)
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusImage))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.displayName)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            HStack(spacing: 8) {
                                Text(String(format: "%.2f €", item.totalPrice))
                                if let size = item.selectedSize {
                                    Text("•")
                                    if Double(size) != nil {
                                        Text("\(size) cm")
                                    } else {
                                        Text("\(size)")
                                    }
                                } else if !item.product.dots.isEmpty {
                                    let length = item.product.dots.compactMap { $0.length }.reduce(0, +)
                                    if length > 0 {
                                        Text("•")
                                        Text(String(format: "%.1f cm", length))
                                    }
                                }
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 4) {
                Text("\(item.quantity)×")
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
                
                Stepper("Menge: \(item.quantity)", value: Binding(
                    get: { item.quantity },
                    set: { cartStore.updateQuantity(for: item, quantity: $0) }
                ), in: 1...10)
                .labelsHidden()
            }
        }
        .padding(.vertical, DesignTokens.paddingSmall)
        .listRowBackground(Color(.secondarySystemGroupedBackground))
        .listRowInsets(EdgeInsets(top: DesignTokens.paddingSmall, leading: DesignTokens.paddingMedium, bottom: DesignTokens.paddingSmall, trailing: DesignTokens.paddingMedium))
        .contextMenu {
            Button("Entfernen", role: .destructive) {
                Haptics.tap()
                cartStore.remove(item: item)
            }
            if hasCustomDesign {
                Button("Im Editor bearbeiten") {
                    Haptics.tap()
                    editorStore.chainDesign = item.customDesign ?? ChainDesign()
                    showEditorForItem = item
                }
            }
        }
    }

    @ViewBuilder
    private func cartItemImage(item: CartItem) -> some View {
        if let imageName = item.product.image.first, !imageName.isEmpty {
            RemoteImageView(fileName: imageName, storageFolder: "products")
        } else if let design = item.customDesign, !design.dots.isEmpty {
            // Ketten-Perlen-Vorschau für personalisierte Ketten
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(design.dots) { dot in
                        RemoteImageView(fileName: dot.bead.image, storageFolder: "beads")
                            .frame(
                                width: dot.bead.sizeX * 35,
                                height: dot.bead.sizeY * 35
                            )
                    }
                }
            }
            .frame(width: 56, height: 56)
        } else {
            Image(systemName: "link")
                .font(.title)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.brandSecondaryBackground)
                .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusImage).stroke(Color.brandPrimary, lineWidth: 2))
        }
    }

    @MainActor
    private func startCheckout() async {
        isLoading = true
        do {
            let service = CheckoutService()
            guard let baseURL = URL(string: settingsStore.checkoutBaseURL) else {
                errorMessage = "Checkout-URL ist ungültig."
                isLoading = false
                return
            }
            let config = try await service.preparePaymentSheet(
                items: cartStore.items,
                voucherCode: cartStore.appliedVoucherCode.isEmpty ? nil : cartStore.appliedVoucherCode,
                useStoreCredit: cartStore.useStoreCredit,
                userId: authStore.currentUser?.uid,
                baseURL: baseURL
            )
            paymentSheetConfig = config
            
            if config.isFree {
                // Skip Stripe and complete immediately
                isLoading = false
                await self.handlePaymentResult(.completed)
            } else {
                paymentSheet = CheckoutService.makePaymentSheet(config: config)
                isLoading = false
                // Payment Sheet präsentieren
                paymentSheet?.present(from: topViewController()) { result in
                    Task { await self.handlePaymentResult(result) }
                }
            }
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    private func handlePaymentResult(_ result: PaymentSheetResult) async {
        switch result {
        case .completed:
            // Zahlung erfolgreich → Bestellung speichern
            isSavingOrder = true
            isLoading = true
            let service = CheckoutService()
            let config = paymentSheetConfig
            let items = cartStore.items
            let voucher = cartStore.appliedVoucherCode.isEmpty ? nil : cartStore.appliedVoucherCode
            let userId = authStore.currentUser?.uid
            if let baseURL = URL(string: settingsStore.checkoutBaseURL), let cfg = config {
                await service.saveOrder(
                    paymentIntentId: String(cfg.clientSecret.split(separator: "_secret_").first ?? ""),
                    cartItems: items,
                    voucherCode: voucher,
                    amountCents: cfg.amount,
                    shippingCents: cfg.shippingCents,
                    appliedStoreCreditAmount: cfg.appliedStoreCreditAmount,
                    userId: userId,
                    isFree: cfg.isFree,
                    baseURL: baseURL
                )
            }
            isSavingOrder = false
            isLoading = false
            cartStore.clear()
            showPurchaseSuccessful = true

        case .canceled:
            break // Nutzer hat abgebrochen – nichts tun

        case .failed(let error):
            errorMessage = error.localizedDescription
        }
    }

    /// Holt den aktuell sichtbaren ViewController für die PaymentSheet-Präsentation.
    private func topViewController() -> UIViewController {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first?.rootViewController else {
            return UIViewController()
        }
        var top = root
        while let presented = top.presentedViewController { top = presented }
        return top
    }
}
