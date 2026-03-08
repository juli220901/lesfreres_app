//
//  FeedPostCard.swift
//  Lesfreres
//
//  A single post card in the feed with image, likes, and comments.
//

import SwiftUI

struct FeedPostCard: View {
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var editorStore: EditorStore
    @EnvironmentObject private var appState: AppState
    @Binding var post: FeedPost
    var onDelete: (() -> Void)? = nil
    
    @State private var showComments = false
    @State private var isLiking = false
    @State private var showLoginAlert = false
    @State private var showLikeAnimation = false // State for the heart animation
    @State private var showDeleteConfirm = false
    
    private var hasChainData: Bool {
        post.chainDots != nil && !(post.chainDots?.isEmpty ?? true)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Author header
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                
                Text(post.authorUsername)
                    .font(.custom("CourierNewPS-BoldMT", size: 15))
                
                Spacer()
                
                // Show delete button for own posts
                if authStore.currentUser?.uid == post.authorId {
                    Button {
                        showDeleteConfirm = true
                    } label: {
                        Image(systemName: "trash")
                            .font(.subheadline)
                            .foregroundStyle(.red)
                            .padding(4)
                    }
                    .padding(.trailing, 4)
                }
                
                Text(timeAgoString(from: post.timestamp))
                    .font(.custom("CourierNewPSMT", size: 12))
                    .foregroundStyle(.primary) // Maximized contrast (was .secondary/tertiary)
            }
            .padding(.horizontal, DesignTokens.paddingMedium)
            .padding(.vertical, DesignTokens.paddingSmall)
            
            // Image - Photo is the focus
            ZStack(alignment: .center) { // Changed alignment to center for the heart animation
                // Use a nested ZStack for the image content to keep existing alignment logic
                ZStack(alignment: .bottomTrailing) {
                    AsyncImage(url: URL(string: post.imageURL)) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(Color(.secondarySystemGroupedBackground))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    ProgressView()
                                }
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .border(Color.brandPrimary, width: 2)
                        case .failure:
                            Rectangle()
                                .fill(Color(.secondarySystemGroupedBackground))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                        .foregroundStyle(.secondary)
                                }
                        @unknown default:
                            EmptyView()
                        }
                    }
                    
                    // Chain badge - shows if post has chain data
                    if hasChainData {
                        Label("Kette öffnen", systemImage: "link")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                            .padding(DesignTokens.paddingSmall)
                    }
                }
                
                // Heart Animation Overlay
                if showLikeAnimation {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.white)
                        .shadow(radius: 10)
                        .scaleEffect(showLikeAnimation ? 1.0 : 0.5)
                        .opacity(showLikeAnimation ? 1.0 : 0.0)
                        .transition(.scale)
                }
            }
            .contentShape(Rectangle()) // Ensure the whole area is tappable
            .onTapGesture(count: 2) {
                handleDoubleTap()
            }
            .onTapGesture(count: 1) {
                if hasChainData {
                    openChainInEditor()
                }
            }
            
            // Caption (if present)
            if let caption = post.caption, !caption.isEmpty {
                Text(caption)
                    .font(.custom("CourierNewPSMT", size: 15))
                    .padding(.horizontal, DesignTokens.paddingMedium)
                    .padding(.top, DesignTokens.paddingSmall)
            }
            
            // Actions bar (like, comment)
            HStack(spacing: DesignTokens.paddingLarge) {
                // Like button
                Button {
                    handleLikeTap()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: post.likedByCurrentUser ? "heart.fill" : "heart")
                            .font(.title3)
                            .foregroundStyle(post.likedByCurrentUser ? .red : .primary)
                            .symbolEffect(.bounce, value: post.likedByCurrentUser)
                        
                        Text("\(post.likeCount)")
                            .font(.custom("CourierNewPSMT", size: 15))
                            .foregroundStyle(.primary)
                    }
                }
                .disabled(isLiking)
                
                // Comment button
                Button {
                    if authStore.isLoggedIn {
                        showComments = true
                    } else {
                        showLoginAlert = true
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.right")
                            .font(.title3)
                        
                        Text("\(post.commentCount)")
                            .font(.custom("CourierNewPSMT", size: 15))
                            .foregroundStyle(.primary)
                    }
                }
                .foregroundStyle(.primary)
                
                Spacer()
            }
            .padding(.horizontal, DesignTokens.paddingMedium)
            .padding(.vertical, DesignTokens.paddingSmall)
        }
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                .fill(Color.white.opacity(0.1))
                .background(.ultraThinMaterial)
        )
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard).stroke(Color.primary.opacity(0.1), lineWidth: 0.5))
        .sheet(isPresented: $showComments) {
            CommentsView(post: $post)
        }
        .alert("Anmelden erforderlich", isPresented: $showLoginAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Melden Sie sich an, um zu liken und kommentieren.")
        }
        .confirmationDialog("Post löschen?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) {
                deletePost()
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("Möchtest du diesen Post wirklich unwiderruflich löschen?")
        }
    }
    
    private func deletePost() {
        Task {
            let success = await FirebaseService.shared.deletePost(postId: post.id, imageURL: post.imageURL)
            if success {
                onDelete?()
            }
        }
    }
    
    private func openChainInEditor() {
        guard let dots = post.chainDots else { return }
        
        // Convert SavedChainDots to ChainDots for the editor
        var chainDots: [ChainDot] = []
        for savedDot in dots {
            if let bead = editorStore.beads.first(where: { $0.image == savedDot.image }) {
                chainDots.append(ChainDot(bead: bead))
            }
        }
        
        // Track the original author so they get store credit, but don't track it if the current user views their own chain
        let originAuthorId = (authStore.currentUser?.uid != post.authorId) ? post.authorId : nil
        
        // Set the design in editor store
        editorStore.chainDesign = ChainDesign(
            name: "Geteilte Kette",
            dots: chainDots,
            closureType: ClosureType(rawValue: post.closureType ?? "") ?? .silver,
            inspirationAuthorId: originAuthorId
        )
        
        // Navigate to editor tab
        appState.selectedTab = 2
    }
    
    private func handleLikeTap() {
        guard authStore.isLoggedIn, let userId = authStore.currentUser?.uid else {
            showLoginAlert = true
            return
        }
        
        isLiking = true
        
        Task {
            if post.likedByCurrentUser {
                // Unlike
                let success = await FirebaseService.shared.unlikePost(postId: post.id, userId: userId)
                if success {
                    post.likedByCurrentUser = false
                    post.likeCount = max(0, post.likeCount - 1)
                }
            } else {
                // Like
                let success = await FirebaseService.shared.likePost(postId: post.id, userId: userId)
                if success {
                    post.likedByCurrentUser = true
                    post.likeCount += 1
                }
            }
            isLiking = false
        }
    }
    
    private func handleDoubleTap() {
        guard authStore.isLoggedIn else {
            showLoginAlert = true
            return
        }
        
        // Trigger animation
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            showLikeAnimation = true
        }
        
        // Hide animation after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation {
                showLikeAnimation = false
            }
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
        
        // Only like if not already liked
        if !post.likedByCurrentUser {
            handleLikeTap()
        }
    }

    private func timeAgoString(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale(identifier: "de_DE")
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    FeedPostCard(
        post: .constant(FeedPost(
            id: "1",
            imageURL: "https://picsum.photos/400",
            authorId: "user1",
            authorUsername: "testuser",
            likeCount: 42,
            commentCount: 5,
            timestamp: Date(),
            caption: "Meine neue Kette! 💎",
            chainDots: nil,
            closureType: nil
        ))
    )
    .environmentObject(AuthStore())
    .environmentObject(EditorStore())
    .environmentObject(AppState())
    .padding()
}
