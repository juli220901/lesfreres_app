//
//  ProfileView.swift
//  Lesfreres
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var appState: AppState
    @State private var recentChains: [SavedChain] = []
    @State private var isLoadingChains = true
    @State private var storeCreditBalance: Double = 0.0
    @State private var showInlineTitle = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Base background color (Pure black in dark mode)
                (colorScheme == .dark ? Color.black : Color.white)
                    .ignoresSafeArea()
                
                // Background Tile Pattern (matches website)
                if let bgImage = ImageLoader.loadPlatformImage(named: "background.jpg", subdirectory: "Resources/images/startPage") {
                    #if os(macOS)
                    Image(nsImage: bgImage)
                        .resizable(resizingMode: .tile)
                        .modifier(BackgroundPatternModifier(colorScheme: colorScheme))
                        .ignoresSafeArea()
                    #else
                    Image(uiImage: bgImage)
                        .resizable(resizingMode: .tile)
                        .modifier(BackgroundPatternModifier(colorScheme: colorScheme))
                        .ignoresSafeArea()
                    #endif
                }
                
                List {
                    // Header with Large Title and Logo
                    Section {
                        GeometryReader { geo in
                            let minY = geo.frame(in: .named("profile_scroll")).minY
                            HStack(alignment: .center, spacing: 20) { // Increased spacing
                                Text("Mein Profil")
                                    .font(.custom("CourierNewPS-BoldMT", size: 34))
                                
                                LocalImageView(name: "Logo.png", subdirectory: "Resources/images/startPage")
                                    .frame(height: 32)
                                    .modifier(ColorInvertModifier(active: colorScheme == .dark)) // Invert logo for dark mode
                                    .offset(y: 2)
                                
                                Spacer()
                            }
                            .onChange(of: minY) { newValue in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    showInlineTitle = newValue < -20
                                }
                            }
                        }
                        .frame(height: 50)
                        .padding(.top, 8)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    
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
                    .listRowBackground(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.5).background(.ultraThinMaterial))
                    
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
                        .listRowBackground(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.5).background(.ultraThinMaterial))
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
                    .listRowBackground(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.5).background(.ultraThinMaterial))
                    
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
                    .listRowBackground(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.5).background(.ultraThinMaterial))
                    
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
                    .listRowBackground(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.5).background(.ultraThinMaterial))
                    
                    // Info Section
                    Section("Rechtliches & Info") {
                        NavigationLink {
                            InfoPagesView()
                        } label: {
                            Label("Informationen", systemImage: "info.circle")
                        }
                    }
                    .listRowBackground(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.5).background(.ultraThinMaterial))
                    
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
                    .listRowBackground(Color.white.opacity(colorScheme == .dark ? 0.1 : 0.5).background(.ultraThinMaterial))
                }
                .coordinateSpace(name: "profile_scroll")
                .navigationTitle("")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        if showInlineTitle {
                            HStack(spacing: 12) {
                                Text("Mein Profil")
                                    .font(.custom("CourierNewPS-BoldMT", size: 17))
                                LocalImageView(name: "Logo.png", subdirectory: "Resources/images/startPage")
                                    .frame(height: 18)
                                    .modifier(ColorInvertModifier(active: colorScheme == .dark)) // Invert for dark mode
                                    .offset(y: 1)
                            }
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                }
                .font(.custom("CourierNewPSMT", size: 16))
                .task {
                    await loadRecentChains()
                    await loadStoreCreditBalance()
                }
                .scrollContentBackground(.hidden)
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

struct BackgroundPatternModifier: ViewModifier {
    var colorScheme: ColorScheme
    func body(content: Content) -> some View {
        if colorScheme == .dark {
            content
                .colorInvert() // White BG -> Black, Black Text -> White
                .opacity(0.4) // "Pale gray" effect on black
                .blendMode(.plusLighter) // Ensures it glows subtly on black
        } else {
            content
                .opacity(0.7) // Increased from 0.3 for better visibility in light mode
                .blendMode(.multiply) // Black text darkens the white BG
        }
    }
}

struct ColorInvertModifier: ViewModifier {
    var active: Bool
    func body(content: Content) -> some View {
        if active {
            content
                .colorInvert()
                .hueRotation(.degrees(180)) // Flip colors then flip hue back to keep blue as blue
        } else {
            content
        }
    }
}

