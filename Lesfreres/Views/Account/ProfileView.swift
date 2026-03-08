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
            ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header Spacer for GeometryReader tracking
                        Color.clear.frame(height: 10)
                            .background(
                                GeometryReader { geo in
                                    let minY = geo.frame(in: .named("profile_scroll")).minY
                                    Color.clear.onChange(of: minY) { newValue in
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            showInlineTitle = newValue < -60
                                        }
                                    }
                                }
                            )
                        
                        // Large Title and Logo (Top of Scroll)
                        HStack(alignment: .center, spacing: 20) {
                            Text("Mein Profil")
                                .font(.custom("CourierNewPS-BoldMT", size: 34))
                            
                            LocalImageView(name: "Logo.png", subdirectory: "Resources/images/startPage")
                                .frame(height: 32)
                                .modifier(ColorInvertModifier(active: colorScheme == .dark))
                                .offset(y: 2)
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        // User Info Card
                        NavigationLink {
                            UserSettingsView()
                        } label: {
                            HStack(spacing: 16) {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 60))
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
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)
                        
                        // Recent Chains Dashboard (if any)
                        if !recentChains.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Meine Ketten")
                                        .font(.headline)
                                    Spacer()
                                    NavigationLink {
                                        SavedChainsView()
                                    } label: {
                                        Text("Alle")
                                            .font(.subheadline)
                                            .foregroundStyle(.blue)
                                    }
                                }
                                .padding(.horizontal)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(recentChains) { chain in
                                            VStack(alignment: .leading, spacing: 8) {
                                                // Preview image
                                                ScrollView(.horizontal, showsIndicators: false) {
                                                    HStack(spacing: 0) {
                                                        ForEach(Array(chain.dots.enumerated()), id: \.offset) { _, dot in
                                                            RemoteImageView(fileName: dot.image, storageFolder: "beads")
                                                                .frame(width: dot.sizeX * 12, height: dot.sizeY * 12)
                                                        }
                                                    }
                                                }
                                                .frame(height: 30)
                                                .disabled(true)
                                                
                                                Text(chain.name)
                                                    .font(.caption)
                                                    .fontWeight(.bold)
                                                    .lineLimit(1)
                                                
                                                Text(String(format: "%.2f €", chain.calculatedCost))
                                                    .font(.system(size: 10, weight: .semibold))
                                                    .foregroundStyle(.secondary)
                                            }
                                            .padding(12)
                                            .frame(width: 120)
                                            .background(Color.white.opacity(0.1))
                                            .cornerRadius(16)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                                            )
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            // Feed / Discover
                            NavigationLink {
                                FeedView()
                            } label: {
                                tileView(title: "Feed", icon: "photo.stack", color: .blue)
                            }
                            
                            // Store Credit (Tile version)
                            if storeCreditBalance > 0 {
                                tileView(title: String(format: "%.2f €", storeCreditBalance), icon: "star.bubble.fill", color: .orange)
                            }
                            
                            // Orders
                            NavigationLink {
                                OrderHistoryView()
                            } label: {
                                tileView(title: "Bestellungen", icon: "shippingbox.fill", color: .green)
                            }
                            
                            // Shop
                            Button {
                                appState.selectedTab = 1
                            } label: {
                                tileView(title: "Zum Shop", icon: "bag.fill", color: .purple)
                            }
                            
                            // New Chain
                            Button {
                                appState.selectedTab = 2
                            } label: {
                                tileView(title: "Neue Kette", icon: "wand.and.stars", color: .pink)
                            }
                            
                            // Posts
                            NavigationLink {
                                MyPostsView()
                            } label: {
                                tileView(title: "Meine Posts", icon: "photo.on.rectangle.angled", color: .orange)
                            }
                            
                            // Settings
                            NavigationLink {
                                UserSettingsView()
                            } label: {
                                tileView(title: "Settings", icon: "gearshape.fill", color: .gray)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Legal & Info Wide Tiles
                        VStack(spacing: 12) {
                            NavigationLink {
                                InfoPagesView()
                            } label: {
                                wideActionTile(title: "Informationen", icon: "info.circle.fill")
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        // Logout Button
                        Button(role: .destructive) {
                            authStore.signOut()
                        } label: {
                            Text("Ausloggen")
                                .fontWeight(.bold)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(20)
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                    .padding(.top)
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
                                    .modifier(ColorInvertModifier(active: colorScheme == .dark))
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
                .onChange(of: authStore.currentUser?.uid) { userId in
                    if userId != nil {
                        Task {
                            await loadRecentChains()
                            await loadStoreCreditBalance()
                        }
                    }
            }
            .brandedBackground()
        }
    }
    
    // Helper view for grid tiles
    private func tileView(title: String, icon: String, color: Color) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 120)
        .background(Color.white.opacity(0.1))
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
    }
    
    // Helper view for wide tiles
    private func wideActionTile(title: String, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .font(.headline)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
        )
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

