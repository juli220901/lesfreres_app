//
//  UserProfile.swift
//  Lesfreres
//

import Foundation

/// User profile containing username linked to Firebase Auth UID
struct UserProfile: Identifiable, Codable {
    let uid: String
    let username: String
    let createdAt: Date
    
    var id: String { uid }
}
