//
//  ProfileView.swift
//  Lesfreres
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var appState: AppState
    @State private var recentChains: [SavedChain] = []
    @State private var isLoadingChains = true
    @State private var storeCreditBalance: Double = 0.0
    
    var body: some View {
        NavigationStack {
            List {
                // User Info Section
                Section {
                    NavigationLink {
                        UserSettingsView()
                    } label: {
                        HStack(spacing: DesignTokens.paddingMedium) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(.secondary)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                if let username = authStore.currentUser?.username, !username.isEmpty {
                                    Text("@\(username)")
                                        .font(.headline)
                                } else if let displayName = authStore.currentUser?.displayName, !displayName.isEmpty {
                                    Text(displayName)
                                        .font(.headline)
                                }
                                if let email = authStore.currentUser?.email {
                                    Text(email)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, DesignTokens.paddingSmall)
                    }
                }
                
                // Store Credit Section
                if storeCreditBalance > 0 {
                    Section {
                        HStack {
                            Label("Verfügbares Guthaben", systemImage: "star.circle.fill")
                                .foregroundStyle(.orange)
                            Spacer()
                            Text(String(format: "%.2f €", storeCreditBalance))
                                .fontWeight(.bold)
                        }
                    }
                }
                
                // Recent Chains Section
                Section {
                    if isLoadingChains {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    } else if recentChains.isEmpty {
                        Text("Keine gespeicherten Ketten")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(recentChains) { chain in
                            NavigationLink {
                                SavedChainsView()
                            } label: {
                                chainRow(chain)
                            }
                        }
                    }
                    
                    NavigationLink {
                        SavedChainsView()
                    } label: {
                        Label("Alle Ketten anzeigen", systemImage: "arrow.right.circle")
                    }
                } header: {
                    Text("Meine Ketten")
                }
                
                // Orders Section
                Section {
                    NavigationLink {
                        OrderHistoryView()
                    } label: {
                        Label("Meine Bestellungen", systemImage: "shippingbox")
                    }
                } header: {
                    Text("Bestellungen")
                }
                
                // Quick Actions
                Section("Schnellzugriff") {
                    NavigationLink {
                        MyPostsView()
                    } label: {
                        Label("Meine Posts", systemImage: "photo.on.rectangle")
                    }
                    
                    Button {
                        appState.selectedTab = 2 // Editor tab
                    } label: {
                        Label("Neue Kette gestalten", systemImage: "wand.and.stars")
                    }
                    
                    Button {
                        appState.selectedTab = 1 // Shop tab
                    } label: {
                        Label("Shop besuchen", systemImage: "bag")
                    }
                }
                
                // Info Section
                Section("Rechtliches & Info") {
                    NavigationLink {
                        InfoPagesView()
                    } label: {
                        Label("Informationen", systemImage: "info.circle")
                    }
                }
                
                // Account Section
                Section {
                    Button(role: .destructive) {
                        authStore.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Ausloggen")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Mein Profil")
            .font(.custom("CourierNewPSMT", size: 16))
            .task {
                await loadRecentChains()
                await loadStoreCreditBalance()
            }
        }
    }
    
    private func chainRow(_ chain: SavedChain) -> some View {
        HStack {
            // Chain dots preview – scrollable, fills available width
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(chain.dots.enumerated()), id: \.offset) { _, dot in
                        RemoteImageView(fileName: dot.image, storageFolder: "beads")
                            .frame(width: dot.sizeX * 20, height: dot.sizeY * 20)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(chain.name)
                    .font(.subheadline)
                    .lineLimit(1)
                Text(String(format: "%.2f €", chain.calculatedCost))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .fixedSize()
        }
    }
    
    private func loadRecentChains() async {
        guard let userId = authStore.currentUser?.uid else {
            isLoadingChains = false
            return
        }
        
        let chains = await FirebaseService.shared.fetchSavedChains(userId: userId)
        recentChains = Array(chains.prefix(3))
        isLoadingChains = false
    }
    
    private func loadStoreCreditBalance() async {
        guard let userId = authStore.currentUser?.uid else { return }
        storeCreditBalance = await FirebaseService.shared.fetchStoreCredits(userId: userId)
    }
}

#Preview {
    let authStore = AuthStore()
    return ProfileView()
        .environmentObject(authStore)
        .environmentObject(AppState())
}

