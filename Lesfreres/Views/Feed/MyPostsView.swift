//
//  MyPostsView.swift
//  Lesfreres
//
//  View showing the user's own posts with delete functionality.
//

import SwiftUI

struct MyPostsView: View {
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var editorStore: EditorStore
    @EnvironmentObject private var appState: AppState
    
    @State private var posts: [FeedPost] = []
    @State private var isLoading = true
    @State private var postToDelete: FeedPost?
    @State private var showDeleteConfirmation = false
    
    private let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2)
    ]
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Laden...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if posts.isEmpty {
                ContentUnavailableView(
                    "Keine Posts",
                    systemImage: "photo.on.rectangle.angled",
                    description: Text("Du hast noch keine Bilder geteilt.")
                )
            } else {
                postsGrid
            }
        }
        .brandedBackground()
        .navigationTitle("Meine Posts")
        .task {
            await loadPosts()
        }
        .confirmationDialog(
            "Post löschen?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Löschen", role: .destructive) {
                if let post = postToDelete {
                    deletePost(post)
                }
            }
            Button("Abbrechen", role: .cancel) {
                postToDelete = nil
            }
        } message: {
            Text("Der Post und alle zugehörigen Likes und Kommentare werden dauerhaft gelöscht.")
        }
    }
    
    private var postsGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(posts) { post in
                    PostGridItem(post: post) {
                        postToDelete = post
                        showDeleteConfirmation = true
                    } onTap: {
                        openChainInEditor(post)
                    }
                }
            }
        }
    }
    
    private func loadPosts() async {
        guard let userId = authStore.currentUser?.uid else {
            isLoading = false
            return
        }
        
        posts = await FirebaseService.shared.fetchUserPosts(userId: userId)
        isLoading = false
    }
    
    private func deletePost(_ post: FeedPost) {
        Task {
            let success = await FirebaseService.shared.deletePost(
                postId: post.id,
                imageURL: post.imageURL
            )
            
            if success {
                withAnimation {
                    posts.removeAll { $0.id == post.id }
                }
            }
        }
    }
    
    private func openChainInEditor(_ post: FeedPost) {
        guard let dots = post.chainDots, !dots.isEmpty else { return }
        
        var chainDots: [ChainDot] = []
        for savedDot in dots {
            if let bead = editorStore.beads.first(where: { $0.image == savedDot.image }) {
                chainDots.append(ChainDot(bead: bead))
            }
        }
        
        editorStore.chainDesign = ChainDesign(
            name: "Geteilte Kette",
            dots: chainDots,
            closureType: ClosureType(rawValue: post.closureType ?? "") ?? .silver
        )
        
        appState.selectedTab = 2
    }
}

// MARK: - Post Grid Item

private struct PostGridItem: View {
    let post: FeedPost
    let onDelete: () -> Void
    let onTap: () -> Void
    
    private var hasChainData: Bool {
        post.chainDots != nil && !(post.chainDots?.isEmpty ?? true)
    }
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            AsyncImage(url: URL(string: post.imageURL)) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color(.secondarySystemGroupedBackground))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay { ProgressView() }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                        .aspectRatio(1, contentMode: .fill)
                        .clipped()
                case .failure:
                    Rectangle()
                        .fill(Color(.secondarySystemGroupedBackground))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay {
                            Image(systemName: "photo")
                                .foregroundStyle(.secondary)
                        }
                @unknown default:
                    EmptyView()
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .onTapGesture {
                if hasChainData {
                    onTap()
                }
            }
            
            // Delete button
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash.fill")
                    .font(.caption)
                    .foregroundStyle(.white)
                    .padding(6)
                    .background(.red, in: Circle())
            }
            .padding(4)
            
            // Chain indicator
            if hasChainData {
                VStack {
                    Spacer()
                    HStack {
                        Image(systemName: "link")
                            .font(.caption)
                            .foregroundStyle(.white)
                            .padding(4)
                            .background(.ultraThinMaterial, in: Circle())
                        Spacer()
                    }
                }
                .padding(4)
            }
        }
    }
}

#Preview {
    NavigationStack {
        MyPostsView()
    }
    .environmentObject(AuthStore())
    .environmentObject(EditorStore())
    .environmentObject(AppState())
}
