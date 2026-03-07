//
//  SwipeableChainCard.swift
//  Lesfreres
//

import SwiftUI

struct SwipeableChainCard: View {
    let chain: SavedChain
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onAddToCart: () -> Void
    
    @State private var offset: CGFloat = 0
    @State private var isDeleting = false
    
    private let deleteThreshold: CGFloat = -100
    private let editThreshold: CGFloat = 100
    
    var body: some View {
        ZStack {
            // Background colors for swipe indication
            HStack {
                // Edit background (right swipe)
                HStack {
                    Image(systemName: "pencil")
                        .font(.title2)
                        .foregroundStyle(.white)
                    Text("Bearbeiten")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                    Spacer()
                }
                .padding(.leading, DesignTokens.paddingMedium)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.blue)
                
                // Delete background (left swipe)
                HStack {
                    Spacer()
                    Text("Löschen")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                    Image(systemName: "trash")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .padding(.trailing, DesignTokens.paddingMedium)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.red)
            }
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
            
            // Main card content
            cardContent
                .offset(x: offset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            offset = value.translation.width
                        }
                        .onEnded { value in
                            handleSwipeEnd(velocity: value.predictedEndTranslation.width)
                        }
                )
        }
    }
    
    private var cardContent: some View {
        VStack(alignment: .leading, spacing: DesignTokens.paddingSmall) {
            // Header with name and actions
            HStack {
                Text(chain.name)
                    .font(.headline)
                
                Spacer()
                

                
                Button {
                    onAddToCart()
                } label: {
                    Image(systemName: "cart.badge.plus")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
                .buttonStyle(.plain)
            }
            
            // Dots preview
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(chain.dots.enumerated()), id: \.offset) { _, dot in
                        RemoteImageView(fileName: dot.image, storageFolder: "beads")
                            .frame(
                                width: dot.sizeX * 35,
                                height: dot.sizeY * 35
                            )
                    }
                }
                .padding(.vertical, DesignTokens.paddingSmall)
            }
            
            // Info row
            HStack {
                Text(String(format: "%.2f €", chain.calculatedCost))
                    .font(.subheadline.bold())
                
                Spacer()
                
                Text(String(format: "%.1f cm", chain.dots.reduce(0) { $0 + $1.length }))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                        .fill(deleteOverlayColor)
                )
        )
    }
    
    // Red tint that increases as user swipes left
    private var deleteOverlayColor: Color {
        if offset < 0 {
            let progress = min(abs(offset) / abs(deleteThreshold), 1.0)
            return Color.red.opacity(progress * 0.3)
        }
        return Color.clear
    }
    
    private func handleSwipeEnd(velocity: CGFloat) {
        let shouldDelete = offset < deleteThreshold || (offset < -50 && velocity < -200)
        let shouldEdit = offset > editThreshold || (offset > 50 && velocity > 200)
        
        if shouldDelete {
            withAnimation(.easeOut(duration: 0.2)) {
                offset = -UIScreen.main.bounds.width
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                onDelete()
            }
        } else if shouldEdit {
            withAnimation(.spring()) {
                offset = 0
            }
            onEdit()
        } else {
            withAnimation(.spring()) {
                offset = 0
            }
        }
    }
}
