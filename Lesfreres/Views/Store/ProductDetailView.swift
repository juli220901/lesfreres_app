//
//  ProductDetailView.swift
//  Lesfreres
//

import SwiftUI

struct ProductDetailView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var cartStore: CartStore
    @EnvironmentObject private var editorStore: EditorStore
    @Environment(\.dismiss) private var dismiss
    let product: Product

    @State private var selectedSize: String?
    @State private var showCartNotification = false
    @State private var showSizeWarning = false
    @State private var currentImageIndex = 0

    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { geo in
                let imageSize = geo.size.width
                ScrollView {
                    VStack(alignment: .center, spacing: DesignTokens.paddingMedium) {
                        TabView(selection: $currentImageIndex) {
                            ForEach(Array(product.image.enumerated()), id: \.offset) { index, imageName in
                                RemoteImageView(fileName: imageName, storageFolder: "products")
                                    .frame(width: imageSize, height: imageSize)
                                    .clipped()
                                    .tag(index)
                            }
                        }
                        .frame(height: imageSize)
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        
                        if product.image.count > 1 {
                            HStack(spacing: 12) {
                                ForEach(0..<product.image.count, id: \.self) { index in
                                    Button {
                                        withAnimation {
                                            currentImageIndex = index
                                        }
                                    } label: {
                                        Rectangle()
                                            .fill(currentImageIndex == index ? Color.brandPrimary : Color.brandBackground)
                                            .overlay(Rectangle().stroke(Color.brandPrimary, lineWidth: 2))
                                            .frame(
                                                width: currentImageIndex == index ? 16 : 10,
                                                height: currentImageIndex == index ? 16 : 10
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.top, DesignTokens.paddingSmall)
                        }

                    VStack(alignment: .center, spacing: DesignTokens.paddingSmall) {
                        Text(product.name)
                            .font(.custom("CourierNewPS-BoldMT", size: 28))
                            .multilineTextAlignment(.center)
                        if product.sale {
                            HStack(spacing: 8) {
                                Text(String(format: "%.2f €", product.cost))
                                    .font(.custom("CourierNewPSMT", size: 20))
                                    .strikethrough()
                                    .foregroundStyle(.secondary)
                                Text(String(format: "%.2f €", product.saleCost))
                                    .font(.custom("CourierNewPS-BoldMT", size: 20))
                                    .foregroundStyle(.red)
                            }
                        } else {
                            Text(String(format: "%.2f €", product.cost))
                                .font(.custom("CourierNewPS-BoldMT", size: 20))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)

                    if let sizes = product.size {
                        VStack(alignment: .center, spacing: DesignTokens.paddingSmall) {
                            Text("Größe")
                                .font(.headline)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: DesignTokens.paddingSmall) {
                                    Spacer(minLength: 0)
                                    ForEach(sizes.filter { $0.active }, id: \.value) { size in
                                        Button(size.value) {
                                            Haptics.tap()
                                            selectedSize = size.value
                                        }
                                        .frame(minWidth: 44, minHeight: 44)
                                        .background(selectedSize == size.value ? Color.brandPrimary : Color.brandBackground, in: RoundedRectangle(cornerRadius: 4))
                                        .foregroundStyle(selectedSize == size.value ? Color.brandInverted : Color.brandPrimary)
                                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.brandPrimary, lineWidth: 2))
                                        .buttonStyle(.plain)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal)
                                .frame(minWidth: geo.size.width)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }

                    VStack(spacing: DesignTokens.paddingSmall) {
                        if showSizeWarning {
                            Text("Bitte wähle zuerst eine Größe aus")
                                .font(.caption.bold())
                                .foregroundStyle(.red)
                                .transition(.opacity)
                        }

                        Button("In den Warenkorb") {
                            Haptics.tap()
                            
                            // Check if size selection is required
                            if let sizes = product.size, !sizes.isEmpty, selectedSize == nil {
                                UINotificationFeedbackGenerator().notificationOccurred(.error)
                                withAnimation {
                                    showSizeWarning = true
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    withAnimation {
                                        showSizeWarning = false
                                    }
                                }
                                return
                            }
                            
                            cartStore.add(product: product, size: selectedSize)
                            withAnimation(.spring()) {
                                showCartNotification = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation {
                                    showCartNotification = false
                                }
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .frame(maxWidth: 320)

                        if product.customize {
                            Button("Im Editor anpassen") {
                                Haptics.tap()
                                editorStore.chainDesign = chainDesignFromProduct()
                                appState.selectedTab = 2
                                dismiss()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            .frame(maxWidth: 320)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)

                    productDetailsSection
                }
                }
            }
            
            // Cart notification banner
            if showCartNotification {
                HStack {
                    Image(systemName: "cart.fill")
                    Text("Warenkorb: \(cartStore.totalQuantity) Artikel")
                        .font(.subheadline.bold())
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.accentColor, in: Capsule())
                .shadow(radius: 4)
                .padding(.top, 20)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(100)
            }
        }
        .brandedBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }


    @ViewBuilder
    private var productDetailsSection: some View {
        if productDetailsSectionHasContent {
            VStack(alignment: .leading, spacing: DesignTokens.paddingSmall) {
                if let header = product.descriptionheader, !header.isEmpty {
                    Text(header)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                ForEach(Array(productDetailsUlItems.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .top, spacing: 6) {
                        Text("•")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Text(item)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DesignTokens.paddingMedium)
            .background(Color.brandSecondaryBackground, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
            .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard).stroke(Color.brandPrimary, lineWidth: 2))
            .padding(.horizontal, DesignTokens.paddingMedium)
            .padding(.top, DesignTokens.paddingSmall)
            .padding(.bottom, DesignTokens.paddingLarge)
        }
    }

    private var productDetailsSectionHasContent: Bool {
        (product.descriptionheader != nil && !(product.descriptionheader ?? "").isEmpty)
            || !productDetailsUlItems.isEmpty
    }

    private var productDetailsUlItems: [String] {
        [product.descriptionul1, product.descriptionul2, product.descriptionul3, product.descriptionul4].compactMap { $0 }
    }

    /// Erstellt ein ChainDesign aus der Produkt-Kette (product.dots), damit die Kette direkt im Editor geladen wird.
    private func chainDesignFromProduct() -> ChainDesign {
        let closureType: ClosureType = (product.closure?.lowercased() == "gold") ? .gold : .silver
        guard !product.dots.isEmpty else {
            return ChainDesign(closureType: closureType)
        }
        let chainDots: [ChainDot] = product.dots.compactMap { productDot in
            guard let imageName = productDot.image else { return nil }
            let nameWithoutExt = (imageName as NSString).deletingPathExtension
            guard let bead = editorStore.beads.first(where: { bead in
                bead.name == imageName
                    || bead.name == nameWithoutExt
                    || (bead.image as NSString).deletingPathExtension == nameWithoutExt
                    || (bead.imageEditor as NSString).deletingPathExtension == nameWithoutExt
                    || bead.image == imageName
                    || bead.imageEditor == imageName
            }) else { return nil }
            return ChainDot(bead: bead)
        }
        return ChainDesign(dots: chainDots, closureType: closureType)
    }
}
