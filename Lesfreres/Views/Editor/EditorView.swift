//
//  EditorView.swift
//  Lesfreres
//

import SwiftUI
import UniformTypeIdentifiers

struct EditorView: View {
    @EnvironmentObject private var editorStore: EditorStore
    @EnvironmentObject private var cartStore: CartStore
    @EnvironmentObject private var authStore: AuthStore
    var editingItem: CartItem? = nil
    @State private var insertIndex: Int? = nil
    @State private var saveMessage: String?
    @State private var draggedBeadID: UUID? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                EditorCanvasView(insertIndex: $insertIndex, draggedBeadID: $draggedBeadID)
                    .frame(height: 172)
                    .padding(.top, 28)
                    .padding(.bottom, 0)
                    .zIndex(1)

                EditorToolbarView()
                    .padding(.horizontal, DesignTokens.paddingMedium)
                    .padding(.top, 2)
                    .padding(.bottom, 2)
                    .zIndex(0)

                Divider()

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DesignTokens.paddingSmall) {
                        Button("Alle") {
                            Haptics.tap()
                            editorStore.selectedCategory = nil
                        }
                        .buttonStyle(CategoryPillStyle(isSelected: editorStore.selectedCategory == nil))
                        ForEach(editorStore.categories, id: \.self) { category in
                            Button(category) {
                                Haptics.tap()
                                editorStore.selectedCategory = category
                            }
                            .buttonStyle(CategoryPillStyle(isSelected: editorStore.selectedCategory == category))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, DesignTokens.paddingSmall)
                }
                .padding(.top, 2)
                .padding(.bottom, 2)

                ScrollView {
                    if editorStore.selectedCategory == "Gruppen" {
                        // Show bead groups
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: DesignTokens.paddingMedium) {
                            ForEach(editorStore.beadGroups) { group in
                                Button {
                                    if editorStore.isDeleteMode {
                                        return
                                    }
                                    let previousIndex = insertIndex
                                    let count = editorStore.insertCount
                                    insertIndex = nil
                                    
                                    if let index = previousIndex {
                                        editorStore.insertRandomBead(from: group, at: index)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                            insertIndex = index + count
                                        }
                                    } else {
                                        editorStore.addRandomBead(from: group)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                            insertIndex = editorStore.chainDesign.dots.count
                                        }
                                    }
                                    Haptics.tap()
                                } label: {
                                    VStack(spacing: 4) {
                                        RemoteImageView(fileName: group.image, storageFolder: "beadGroups")
                                            .frame(width: 70, height: 70)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                        Text(group.name)
                                            .font(.caption)
                                            .foregroundStyle(.primary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, DesignTokens.paddingSmall)
                    } else {
                        // Show individual beads
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: DesignTokens.paddingSmall) {
                            ForEach(editorStore.beads(in: editorStore.selectedCategory)) { bead in
                                Button {
                                    if editorStore.isDeleteMode {
                                        return
                                    }
                                    // Insert at the selected position, or append at end
                                    let previousIndex = insertIndex
                                    let count = editorStore.insertCount
                                    
                                    // Clear insertIndex first to avoid double-gap during animation
                                    insertIndex = nil
                                    
                                    if let index = previousIndex {
                                        editorStore.insert(bead: bead, at: index)
                                        // Move insert position after the newly inserted bead(s)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                            insertIndex = index + count
                                        }
                                    } else {
                                        editorStore.add(bead: bead)
                                        // Set insert position to end (after the new bead)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                            insertIndex = editorStore.chainDesign.dots.count
                                        }
                                    }
                                    Haptics.tap()
                                } label: {
                                    RemoteImageView(fileName: bead.imageEditor, storageFolder: "beads")
                                        .frame(width: 56, height: 56)
                                }
                                .buttonStyle(.plain)
                                // Enable drag from the selection grid: provide the bead name as a plain-text item
                                .onDrag {
                                    // Clear click-selection when starting drag
                                    insertIndex = nil
                                    return NSItemProvider(object: bead.name as NSString)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, DesignTokens.paddingSmall)
                    }
                }

                if draggedBeadID != nil {
                    // Trash Can Drop Zone
                    VStack(spacing: 8) {
                        Image(systemName: "trash")
                            .font(.system(size: 26, weight: .light))
                            .foregroundColor(Color.red.opacity(0.85))
                            .frame(width: 60, height: 60)
                            .background(Color.red.opacity(0.06))
                            .clipShape(Circle())
                        Text("Zum Löschen hier loslassen")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(Color.red.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DesignTokens.paddingMedium)
                    .onDrop(of: [UTType.text], isTargeted: nil) { providers in
                        if let uuid = draggedBeadID {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                if let idx = editorStore.chainDesign.dots.firstIndex(where: { $0.id == uuid }) {
                                    editorStore.chainDesign.dots.remove(at: idx)
                                }
                                draggedBeadID = nil
                            }
                            Haptics.tap()
                            return true
                        }
                        
                        draggedBeadID = nil
                        guard let provider = providers.first else { return false }
                        _ = provider.loadObject(ofClass: NSString.self) { object, _ in
                            // Failsafe for external drops, but usually it's handled above
                        }
                        return true
                    }
                } else {
                    if editingItem == nil {
                        HStack(spacing: DesignTokens.paddingSmall) {
                            Button("Design speichern") {
                                Haptics.tap()
                                Task {
                                    guard let userId = authStore.currentUser?.uid else {
                                        saveMessage = "Bitte zuerst einloggen."
                                        return
                                    }
                                    await FirebaseService.shared.saveChain(design: editorStore.chainDesign, userId: userId)
                                    saveMessage = "Design gespeichert."
                                }
                            }
                            .buttonStyle(SecondaryButtonStyle())

                            Button("In den Warenkorb") {
                                Haptics.tap()
                                cartStore.add(product: customProduct, quantity: 1, size: nil, design: editorStore.chainDesign)
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                        .padding(.horizontal)
                        .padding(.bottom, DesignTokens.paddingSmall)
                    }
                }

                if let saveMessage {
                    Text(saveMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 4)
                }
            }
            .brandedBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: editorStore.chainDesign.dots.count) { _, _ in
                saveMessage = nil
            }
            .overlay(alignment: .center) {
                if let error = editorStore.loadError {
                    EmptyStateView(
                        title: "Perlen konnten nicht geladen werden",
                        message: error
                    )
                }
            }
        }
    }

    private var customProduct: Product {
        Product(
            name: "Individuelle Kette",
            id: -1,
            image: [],
            cost: editorStore.priceEstimate,
            saleCost: editorStore.priceEstimate,
            sale: false,
            closure: editorStore.chainDesign.closureType.rawValue,
            customize: true,
            description1: "Individuelle Kette",
            description2: nil,
            descriptionheader: nil,
            descriptionul1: nil,
            descriptionul2: nil,
            descriptionul3: nil,
            descriptionul4: nil,
            active: true,
            dots: [],
            productCategories: ["Custom"],
            size: nil
        )
    }
}
