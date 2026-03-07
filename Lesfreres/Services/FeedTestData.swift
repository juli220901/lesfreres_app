//
//  FeedTestData.swift
//  Lesfreres
//
//  Development-only utility to seed test data for the feed.
//  Call FeedTestData.seedTestPosts() from a DEBUG button or app launch.
//

import Foundation

#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

enum FeedTestData {
    
    /// Sample image URLs from Unsplash (royalty-free)
    static let sampleImageURLs = [
        "https://images.unsplash.com/photo-1611591437281-460bfbe1220a?w=600",  // Jewelry
        "https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=600",  // Necklace
        "https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?w=600",  // Gold chain
        "https://images.unsplash.com/photo-1573408301185-9146fe634ad0?w=600",  // Bracelet
        "https://images.unsplash.com/photo-1602751584552-8ba73aad10e1?w=600",  // Beads
    ]
    
    static let sampleUsernames = ["LesFreres", "JewelryLover", "ChainMaster", "BeadArtist", "GoldVibes"]
    
    /// Seed test posts to Firestore for development
    static func seedTestPosts() async {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        print("🌱 Seeding test feed posts...")
        
        for (index, imageURL) in sampleImageURLs.enumerated() {
            let username = sampleUsernames[index % sampleUsernames.count]
            let daysAgo = index  // Each post 1 day older
            let timestamp = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
            
            let postData: [String: Any] = [
                "imageURL": imageURL,
                "authorId": "test_user_\(index)",
                "authorUsername": username,
                "likeCount": Int.random(in: 5...100),
                "commentCount": Int.random(in: 0...20),
                "timestamp": Timestamp(date: timestamp)
            ]
            
            do {
                let docRef = try await db.collection("posts").addDocument(data: postData)
                print("✅ Created test post: \(docRef.documentID)")
            } catch {
                print("❌ Error creating test post: \(error)")
            }
        }
        
        print("🌱 Test data seeding complete!")
        #else
        print("Firebase not available")
        #endif
    }
    
    /// Remove all test posts (cleanup)
    static func clearTestPosts() async {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("posts")
                .whereField("authorId", isGreaterThanOrEqualTo: "test_user_")
                .whereField("authorId", isLessThan: "test_user_z")
                .getDocuments()
            
            for doc in snapshot.documents {
                try await doc.reference.delete()
                print("🗑️ Deleted test post: \(doc.documentID)")
            }
        } catch {
            print("❌ Error clearing test posts: \(error)")
        }
        #endif
    }
}
