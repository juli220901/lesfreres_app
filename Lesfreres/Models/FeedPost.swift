//
//  FeedPost.swift
//  Lesfreres
//

import Foundation

/// A post in the social media feed
struct FeedPost: Identifiable, Codable {
    let id: String
    let imageURL: String
    let authorId: String
    let authorUsername: String
    var likeCount: Int
    var commentCount: Int
    let timestamp: Date
    
    /// Optional caption/description for the post
    let caption: String?
    
    /// Optional chain data - if present, post can open in editor
    let chainDots: [SavedChainDot]?
    let closureType: String?
    
    /// Whether the current user has liked this post (not stored in Firestore, computed locally)
    var likedByCurrentUser: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, imageURL, authorId, authorUsername, likeCount, commentCount, timestamp
        case caption, chainDots, closureType
    }
}
