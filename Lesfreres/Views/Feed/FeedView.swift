//
//  FeedView.swift
//  Lesfreres
//
//  Social media feed showing photos with likes and comments.
//

import SwiftUI

struct FeedView: View {
    @EnvironmentObject private var authStore: AuthStore
    @State private var posts: [FeedPost] = []
    @State private var isLoading = true
    @State private var showLoginPrompt = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    if isLoading {
                        ProgressView()
                            .padding(.top, 50)
                    } else if posts.isEmpty {
                        emptyStateView
                    } else {
                        ForEach($posts) { $post in
                            FeedPostCard(post: $post) {
                                withAnimation {
                                    posts.removeAll { $0.id == post.id }
                                }
                            }
                            .padding(.bottom, DesignTokens.paddingMedium)
                        }
                    }
                }
                .padding(.horizontal, DesignTokens.paddingMedium)
                .padding(.top, DesignTokens.paddingSmall)
            }
            .refreshable {
                await loadPosts()
            }
            .navigationTitle("Feed")
            .task {
                await loadPosts()
            }
            .onAppear {
                // Re-check like status when view appears (tab switch, back navigation)
                // This catches account changes that happened while on another tab
                Task {
                    await refreshLikeStatus()
                }
            }
            .onChange(of: authStore.currentUser?.uid) { _, _ in
                // Reload posts when user changes (login/logout/switch account)
                posts = [] // Clear immediately to prevent stale like status
                Task {
                    await loadPosts()
                }
            }
            .brandedBackground()
        }
        .alert("Anmelden erforderlich", isPresented: $showLoginPrompt) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Melden Sie sich an, um zu liken und kommentieren.")
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: DesignTokens.paddingMedium) {
            Image(systemName: "photo.stack")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            
            Text("Noch keine Posts")
                .font(.custom("CourierNewPS-BoldMT", size: 20))
            
            Text("Hier werden bald Bilder erscheinen.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            // Debug button to seed test data
            Button {
                Task {
                    await FeedTestData.seedTestPosts()
                    await loadPosts()
                }
            } label: {
                Label("Testdaten laden", systemImage: "arrow.down.circle")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, DesignTokens.paddingMedium)
        }
        .padding(.top, 100)
    }
    
    private func loadPosts() async {
        isLoading = true
        var fetchedPosts = await FirebaseService.shared.fetchFeedPosts()
        
        // IMPORTANT: Always reset like status first
        for i in 0..<fetchedPosts.count {
            fetchedPosts[i].likedByCurrentUser = false
        }
        
        // Then check like status for each post if user is logged in
        if let userId = authStore.currentUser?.uid {
            for i in 0..<fetchedPosts.count {
                let hasLiked = await FirebaseService.shared.hasUserLikedPost(
                    postId: fetchedPosts[i].id,
                    userId: userId
                )
                fetchedPosts[i].likedByCurrentUser = hasLiked
            }
        }
        
        posts = fetchedPosts
        isLoading = false
    }
    
    /// Refresh only the like status for current posts (used on appear)
    private func refreshLikeStatus() async {
        guard !posts.isEmpty else { return }
        
        let userId = authStore.currentUser?.uid
        
        for i in 0..<posts.count {
            if let userId = userId {
                let hasLiked = await FirebaseService.shared.hasUserLikedPost(
                    postId: posts[i].id,
                    userId: userId
                )
                posts[i].likedByCurrentUser = hasLiked
            } else {
                posts[i].likedByCurrentUser = false
            }
        }
    }
}

#Preview {
    FeedView()
        .environmentObject(AuthStore())
}
