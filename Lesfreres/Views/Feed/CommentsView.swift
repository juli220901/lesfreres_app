//
//  CommentsView.swift
//  Lesfreres
//
//  Sheet view showing comments for a post and allowing new comments.
//

import SwiftUI

struct CommentsView: View {
    @EnvironmentObject private var authStore: AuthStore
    @Environment(\.dismiss) private var dismiss
    @Binding var post: FeedPost
    
    @State private var comments: [Comment] = []
    @State private var isLoading = true
    @State private var newCommentText = ""
    @State private var isSubmitting = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Comments list
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: DesignTokens.paddingMedium) {
                        if isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.top, 50)
                        } else if comments.isEmpty {
                            emptyCommentsView
                        } else {
                            ForEach(comments) { comment in
                                CommentRow(
                                    comment: comment,
                                    currentUserId: authStore.currentUser?.uid,
                                    onDelete: {
                                        deleteComment(comment)
                                    }
                                )
                            }
                        }
                    }
                    .padding(DesignTokens.paddingMedium)
                }
                
                Divider()
                
                // Comment input
                if authStore.isLoggedIn {
                    commentInputView
                } else {
                    Text("Melden Sie sich an, um zu kommentieren.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding()
                }
            }
            .navigationTitle("Kommentare")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") {
                        dismiss()
                    }
                }
            }
            .task {
                await loadComments()
            }
        }
    }
    
    private var emptyCommentsView: some View {
        VStack(spacing: DesignTokens.paddingSmall) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            
            Text("Noch keine Kommentare")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text("Sei der Erste!")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 50)
    }
    
    private var commentInputView: some View {
        HStack(spacing: DesignTokens.paddingSmall) {
            TextField("Schreibe einen Kommentar...", text: $newCommentText, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(1...4)
            
            Button {
                submitComment()
            } label: {
                if isSubmitting {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(.white)
                }
            }
            .frame(width: 36, height: 36)
            .background(newCommentText.isEmpty ? Color.gray : Color.accentColor, in: Circle())
            .disabled(newCommentText.isEmpty || isSubmitting)
        }
        .padding(DesignTokens.paddingMedium)
        .background(Color(.secondarySystemGroupedBackground))
    }
    
    private func loadComments() async {
        isLoading = true
        comments = await FirebaseService.shared.fetchComments(postId: post.id)
        isLoading = false
    }
    
    private func submitComment() {
        guard let user = authStore.currentUser,
              let username = user.username ?? user.displayName ?? user.email else {
            return
        }
        
        let text = newCommentText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        isSubmitting = true
        
        Task {
            let success = await FirebaseService.shared.addComment(
                postId: post.id,
                userId: user.uid,
                username: username,
                text: text
            )
            
            if success {
                // Clear input and refresh comments
                newCommentText = ""
                await loadComments()
                // Update post comment count
                post.commentCount += 1
            }
            
            isSubmitting = false
        }
    }
    
    private func deleteComment(_ comment: Comment) {
        Task {
            let success = await FirebaseService.shared.deleteComment(
                commentId: comment.id,
                postId: post.id
            )
            
            if success {
                withAnimation {
                    comments.removeAll { $0.id == comment.id }
                }
                post.commentCount = max(0, post.commentCount - 1)
            }
        }
    }
}

// MARK: - Comment Row

private struct CommentRow: View {
    let comment: Comment
    let currentUserId: String?
    let onDelete: () -> Void
    
    private var isOwnComment: Bool {
        currentUserId == comment.authorId
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(comment.authorUsername)
                    .font(.subheadline.bold())
                
                Spacer()
                
                if isOwnComment {
                    Button(role: .destructive) {
                        onDelete()
                    } label: {
                        Image(systemName: "trash")
                            .font(.caption)
                    }
                }
                
                Text(timeAgoString(from: comment.timestamp))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            
            Text(comment.text)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
        .padding(DesignTokens.paddingSmall)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
    }
    
    private func timeAgoString(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale(identifier: "de_DE")
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    CommentsView(
        post: .constant(FeedPost(
            id: "1",
            imageURL: "",
            authorId: "user1",
            authorUsername: "testuser",
            likeCount: 0,
            commentCount: 0,
            timestamp: Date(),
            caption: nil,
            chainDots: nil,
            closureType: nil
        ))
    )
    .environmentObject(AuthStore())
}
