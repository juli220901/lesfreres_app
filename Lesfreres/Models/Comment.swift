//
//  Comment.swift
//  Lesfreres
//

import Foundation

/// A comment on a feed post
struct Comment: Identifiable, Codable {
    let id: String
    let postId: String
    let authorId: String
    let authorUsername: String
    let text: String
    let timestamp: Date
}
