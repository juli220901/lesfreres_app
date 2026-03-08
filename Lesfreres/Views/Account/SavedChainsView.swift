//
//  SavedChainsView.swift
//  Lesfreres
//

import SwiftUI

struct SavedChainsView: View {
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var editorStore: EditorStore
    @EnvironmentObject private var cartStore: CartStore
    @EnvironmentObject private var appState: AppState
    
    @State private var chains: [SavedChain] = []
    @State private var isLoading = true
    @State private var successMessage: String?
    @State private var errorMessage: String?
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Laden...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if chains.isEmpty {
                ContentUnavailableView(
                    "Keine Ketten gespeichert",
                    systemImage: "link.circle",
                    description: Text("Erstellen Sie im Editor eine Kette und speichern Sie diese.")
                )
            } else {
                chainList
            }
        }
        .brandedBackground()
        .navigationTitle("Gespeicherte Ketten")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task { await loadChains() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
        .task {
            await loadChains()
        }
        .overlay(alignment: .top) {
            if let message = successMessage {
                notificationBanner(message: message, isError: false)
            } else if let message = errorMessage {
                notificationBanner(message: message, isError: true)
            }
        }
    }
    
    private var chainList: some View {
        ScrollView {
            LazyVStack(spacing: DesignTokens.paddingMedium) {
                ForEach(chains) { chain in
                    chainCard(chain)
                }
            }
            .padding()
        }
    }
    
    private func chainCard(_ chain: SavedChain) -> some View {
        SwipeableChainCard(
            chain: chain,
            onEdit: { openInEditor(chain) },
            onDelete: { deleteChain(chain) },
            onAddToCart: { addToCart(chain) }
        )
    }
    
    private func notificationBanner(message: String, isError: Bool) -> some View {
        Text(message)
            .font(.footnote.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, DesignTokens.paddingMedium)
            .padding(.vertical, DesignTokens.paddingSmall)
            .background(isError ? Color.red : Color.green, in: Capsule())
            .padding(.top, DesignTokens.paddingSmall)
            .transition(.move(edge: .top).combined(with: .opacity))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation {
                        successMessage = nil
                        errorMessage = nil
                    }
                }
            }
    }
    
    // MARK: - Actions
    
    private func loadChains() async {
        guard let userId = authStore.currentUser?.uid else {
            isLoading = false
            return
        }
        
        isLoading = true
        chains = await FirebaseService.shared.fetchSavedChains(userId: userId)
        isLoading = false
    }
    
    private func openInEditor(_ chain: SavedChain) {
        // Convert SavedChainDots to ChainDots for the editor
        // First try to find matching beads from the editor store
        var chainDots: [ChainDot] = []
        
        for savedDot in chain.dots {
            // Try to find a matching bead by image name
            if let bead = editorStore.beads.first(where: { $0.image == savedDot.image }) {
                chainDots.append(ChainDot(bead: bead))
            }
        }
        
        // Set the design in editor store
        editorStore.chainDesign = ChainDesign(
            name: chain.name,
            dots: chainDots,
            closureType: ClosureType(rawValue: chain.closure) ?? .silver
        )
        
        // Navigate to editor tab
        appState.selectedTab = 2
        
        withAnimation {
            successMessage = "Kette im Editor geladen"
        }
    }
    
    private func addToCart(_ chain: SavedChain) {
        // Convert saved chain to ChainDesign for cart
        var chainDots: [ChainDot] = []
        
        for savedDot in chain.dots {
            if let bead = editorStore.beads.first(where: { $0.image == savedDot.image }) {
                chainDots.append(ChainDot(bead: bead))
            }
        }
        
        let design = ChainDesign(
            name: chain.name,
            dots: chainDots,
            closureType: ClosureType(rawValue: chain.closure) ?? .silver
        )
        
        // Create a custom product for the saved chain
        let customProduct = Product(
            name: "Individuelle Kette",
            id: Double(chain.id.hashValue),
            image: [],
            cost: chain.calculatedCost,
            saleCost: chain.calculatedCost,
            sale: false,
            closure: chain.closure,
            customize: true,
            description1: nil,
            description2: nil,
            descriptionheader: nil,
            descriptionul1: nil,
            descriptionul2: nil,
            descriptionul3: nil,
            descriptionul4: nil,
            active: true,
            dots: [],
            productCategories: [],
            size: nil
        )
        
        cartStore.add(product: customProduct, quantity: 1, design: design)
        
        withAnimation {
            successMessage = "Kette zum Warenkorb hinzugefügt"
        }
    }
    
    private func deleteChain(_ chain: SavedChain) {
        Task {
            let success = await FirebaseService.shared.deleteSavedChain(chainId: chain.id)
            
            if success {
                withAnimation {
                    chains.removeAll { $0.id == chain.id }
                    successMessage = "Kette gelöscht"
                }
            } else {
                withAnimation {
                    errorMessage = "Fehler beim Löschen"
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SavedChainsView()
    }
    .environmentObject(AuthStore())
    .environmentObject(EditorStore())
    .environmentObject(CartStore())
    .environmentObject(AppState())
}
