//
//  FirebaseService.swift
//  Lesfreres
//

import Foundation
import Combine

#if canImport(FirebaseCore)
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
#endif

final class FirebaseService: ObservableObject {
    static let shared = FirebaseService()

    private init() {}
    
    /// Google Client ID from GoogleService-Info.plist
    var googleClientID: String? {
        #if canImport(FirebaseCore)
        return FirebaseApp.app()?.options.clientID
        #else
        return nil
        #endif
    }

    func configureIfNeeded() {
        #if canImport(FirebaseCore)
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        #endif
    }

    func signInAnonymously() async {
        #if canImport(FirebaseAuth)
        do {
            _ = try await Auth.auth().signInAnonymously()
        } catch {
            print("Firebase Auth error: \(error)")
        }
        #endif
    }
    
    // MARK: - Saved Chains (customKette Collection)
    
    /// Fetch all saved chains for a user from Firestore
    func fetchSavedChains(userId: String) async -> [SavedChain] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("customKette")
                .whereField("userId", isEqualTo: userId)
                .getDocuments()
            
            let chains: [SavedChain] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                // Parse dots array
                let dotsData = data["dots"] as? [[String: Any]] ?? []
                let dots: [SavedChainDot] = dotsData.compactMap { dotData in
                    guard let image = dotData["image"] as? String,
                          let length = dotData["length"] as? Double,
                          let cost = dotData["cost"] as? Double,
                          let sizeX = dotData["sizeX"] as? Double,
                          let sizeY = dotData["sizeY"] as? Double else {
                        return nil
                    }
                    return SavedChainDot(image: image, length: length, cost: cost, sizeX: sizeX, sizeY: sizeY)
                }
                
                return SavedChain(
                    id: doc.documentID,
                    name: data["name"] as? String ?? "",
                    userId: data["userId"] as? String ?? "",
                    dots: dots,
                    cost: data["cost"] as? Double ?? 0,
                    closure: data["closure"] as? String ?? "silver",
                    timestamp: data["timestamp"] as? String,
                    length: data["length"] as? Double
                )
            }
            
            // Sort by timestamp (newest first)
            return chains.sorted { chain1, chain2 in
                guard let t1 = chain1.timestamp, let t2 = chain2.timestamp else {
                    return chain1.timestamp != nil
                }
                return t1 > t2
            }
        } catch {
            print("Firestore fetchSavedChains error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    /// Delete a saved chain by ID
    func deleteSavedChain(chainId: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            try await db.collection("customKette").document(chainId).delete()
            return true
        } catch {
            print("Firestore deleteSavedChain error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }

    func saveChain(design: ChainDesign, userId: String) async {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        let dotsPayload: [[String: Any]] = design.dots.map { dot in
            [
                "image": dot.bead.image,
                "length": dot.bead.length,
                "cost": dot.bead.cost,
                "sizeX": dot.bead.sizeX,
                "sizeY": dot.bead.sizeY
            ]
        }
        
        let payload: [String: Any] = [
            "name": design.name,
            "userId": userId,
            "closure": design.closureType.rawValue,
            "length": design.length,
            "cost": design.dots.reduce(0) { $0 + $1.bead.cost },
            "dots": dotsPayload,
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ]
        
        do {
            let docRef = try await db.collection("customKette").addDocument(data: payload)
            try await docRef.updateData(["id": docRef.documentID])
        } catch {
            print("Firestore saveChain error: \(error)")
        }
        #endif
    }

    func fetchOrders(userId: String) async -> [WebOrder] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("orders")
                .whereField("userId", isEqualTo: userId)
                .order(by: "timestamp", descending: true)
                .getDocuments()
            
            return snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                // Parse items
                let itemsData = data["item"] as? [[String: Any]] ?? []
                let items: [WebOrderItem] = itemsData.compactMap { itemData in
                    guard let description = itemData["description"] as? String,
                          let costItem = itemData["costItem"] as? Double else {
                        return nil
                    }
                    
                    var dots: [SavedChainDot]? = nil
                    if let dotsData = itemData["allDots"] as? [[String: Any]] {
                        dots = dotsData.compactMap { dotData in
                            guard let image = dotData["image"] as? String,
                                  let length = dotData["length"] as? Double,
                                  let cost = dotData["cost"] as? Double,
                                  let sizeX = dotData["sizeX"] as? Double,
                                  let sizeY = dotData["sizeY"] as? Double else {
                                return nil
                            }
                            return SavedChainDot(image: image, length: length, cost: cost, sizeX: sizeX, sizeY: sizeY)
                        }
                    }
                    
                    return WebOrderItem(
                        description: description,
                        costItem: costItem,
                        itemCount: itemData["itemCount"] as? Int ?? 1,
                        allDots: dots,
                        closureType: itemData["closureType"] as? String
                    )
                }
                
                var timestampDate: Date? = nil
                if let ts = data["timestamp"] as? Timestamp {
                    timestampDate = ts.dateValue()
                } else if let tsNum = data["timestamp"] as? Double {
                    timestampDate = Date(timeIntervalSince1970: tsNum / 1000)
                }
                
                let stripeDetails = data["stripeDetails"] as? [String: Any]
                
                let amountTotal = stripeDetails?["amount_total"] as? Double
                let shippingCostDict = stripeDetails?["shipping_cost"] as? [String: Any]
                let stripeShippingCost = shippingCostDict?["amount_total"] as? Double
                
                return WebOrder(
                    id: doc.documentID,
                    timestamp: timestampDate,
                    processed: data["processed"] as? String,
                    items: items,
                    shippingCost: data["shipping_cost"] as? Double,
                    voucher: data["voucher"] as? String,
                    voucherPercent: data["voucherPercent"] as? Double,
                    voucherSale: data["voucherSale"] as? Double,
                    amountTotal: amountTotal,
                    stripeShippingCost: stripeShippingCost
                )
            }
        } catch {
            print("Firestore fetchOrders error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    // MARK: - Voucher Validation
    
    struct VoucherResult {
        let valid: Bool
        let discountAmount: Double  // Fixed amount discount (in euros)
        let discountPercent: Double // Percentage discount
        let message: String?
    }
    
    /// Validate a voucher code directly from Firestore
    func validateVoucher(code: String) async -> VoucherResult {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            // Query vouchers collection where code field equals the input code
            let snapshot = try await db.collection("vouchers")
                .whereField("code", isEqualTo: code)
                .limit(to: 1)
                .getDocuments()
            
            guard let document = snapshot.documents.first else {
                return VoucherResult(valid: false, discountAmount: 0, discountPercent: 0, message: "Gutscheincode nicht gefunden.")
            }
            
            let data = document.data()
            
            // Check if voucher is active
            let active = data["active"] as? Bool ?? false
            guard active else {
                return VoucherResult(valid: false, discountAmount: 0, discountPercent: 0, message: "Gutscheincode ist nicht aktiv.")
            }
            
            // Get discount type and values
            let valueType = data["value"] as? String ?? ""
            let saleAmount = data["sale"] as? Double ?? 0  // Fixed amount in euros
            var salePercent = data["salePercent"] as? Double ?? 0  // Percentage
            
            // If value is "percent", use salePercent as percentage
            // Otherwise use sale as fixed euro amount
            if valueType == "percent" {
                if salePercent == 0 && saleAmount > 0 {
                    salePercent = saleAmount * 100
                }
                return VoucherResult(
                    valid: true,
                    discountAmount: 0,
                    discountPercent: salePercent,
                    message: nil
                )
            } else {
                return VoucherResult(
                    valid: true,
                    discountAmount: saleAmount,
                    discountPercent: 0,
                    message: nil
                )
            }
        } catch {
            print("Firestore voucher validation error: \(error)")
            return VoucherResult(valid: false, discountAmount: 0, discountPercent: 0, message: "Fehler bei der Gutscheinprüfung.")
        }
        #else
        return VoucherResult(valid: false, discountAmount: 0, discountPercent: 0, message: "Firebase nicht verfügbar.")
        #endif
    }
    
    // MARK: - User Profiles (username)
    
    /// Check if a username is available (not already taken)
    func checkUsernameAvailable(username: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("users")
                .whereField("username", isEqualTo: username.lowercased())
                .limit(to: 1)
                .getDocuments()
            
            return snapshot.documents.isEmpty
        } catch {
            print("Firestore checkUsernameAvailable error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    /// Save a user profile with username
    func saveUserProfile(uid: String, username: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        let payload: [String: Any] = [
            "uid": uid,
            "username": username.lowercased(),
            "displayUsername": username, // Preserve original casing for display
            "createdAt": Timestamp(date: Date())
        ]
        
        do {
            try await db.collection("users").document(uid).setData(payload)
            return true
        } catch {
            print("Firestore saveUserProfile error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    /// Fetch username for a user ID
    func fetchUsername(uid: String) async -> String? {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let doc = try await db.collection("users").document(uid).getDocument()
            return doc.data()?["displayUsername"] as? String
        } catch {
            print("Firestore fetchUsername error: \(error)")
            return nil
        }
        #else
        return nil
        #endif
    }
    
    /// Delete user profile from Firestore
    func deleteUserProfile(uid: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            try await db.collection("users").document(uid).delete()
            return true
        } catch {
            print("Firestore deleteUserProfile error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    // MARK: - Feed Posts
    
    /// Fetch feed posts ordered by timestamp
    func fetchFeedPosts(limit: Int = 20) async -> [FeedPost] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            // Force fetch from server to get latest data
            let snapshot = try await db.collection("posts")
                .order(by: "timestamp", descending: true)
                .limit(to: limit)
                .getDocuments(source: .server)
            
            let posts: [FeedPost] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                guard let imageURL = data["imageURL"] as? String,
                      let authorId = data["authorId"] as? String,
                      let authorUsername = data["authorUsername"] as? String,
                      let timestamp = data["timestamp"] as? Timestamp else {
                    return nil
                }
                
                // Parse optional chain dots
                var chainDots: [SavedChainDot]? = nil
                if let dotsData = data["chainDots"] as? [[String: Any]] {
                    chainDots = dotsData.compactMap { dotDict -> SavedChainDot? in
                        guard let image = dotDict["image"] as? String,
                              let length = dotDict["length"] as? Double,
                              let cost = dotDict["cost"] as? Double,
                              let sizeX = dotDict["sizeX"] as? Double,
                              let sizeY = dotDict["sizeY"] as? Double else {
                            return nil
                        }
                        return SavedChainDot(image: image, length: length, cost: cost, sizeX: sizeX, sizeY: sizeY)
                    }
                }
                
                return FeedPost(
                    id: doc.documentID,
                    imageURL: imageURL,
                    authorId: authorId,
                    authorUsername: authorUsername,
                    likeCount: data["likeCount"] as? Int ?? 0,
                    commentCount: data["commentCount"] as? Int ?? 0,
                    timestamp: timestamp.dateValue(),
                    caption: data["caption"] as? String,
                    chainDots: chainDots,
                    closureType: data["closureType"] as? String
                )
            }
            
            return posts
        } catch {
            print("Firestore fetchFeedPosts error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    /// Check if user has liked a post
    func hasUserLikedPost(postId: String, userId: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            // Force fetch from server to ensure accurate like status
            let snapshot = try await db.collection("likes")
                .whereField("postId", isEqualTo: postId)
                .whereField("userId", isEqualTo: userId)
                .limit(to: 1)
                .getDocuments(source: .server)
            
            return !snapshot.documents.isEmpty
        } catch {
            print("Firestore hasUserLikedPost error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    /// Like a post
    func likePost(postId: String, userId: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            // Add like document
            let likeData: [String: Any] = [
                "postId": postId,
                "userId": userId,
                "timestamp": Timestamp(date: Date())
            ]
            _ = try await db.collection("likes").addDocument(data: likeData)
            
            // Increment like count on post
            let postRef = db.collection("posts").document(postId)
            try await postRef.updateData([
                "likeCount": FieldValue.increment(Int64(1))
            ])
            
            return true
        } catch {
            print("Firestore likePost error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    /// Unlike a post
    func unlikePost(postId: String, userId: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            // Find and delete like document
            let snapshot = try await db.collection("likes")
                .whereField("postId", isEqualTo: postId)
                .whereField("userId", isEqualTo: userId)
                .getDocuments()
            
            for doc in snapshot.documents {
                try await doc.reference.delete()
            }
            
            // Decrement like count on post
            let postRef = db.collection("posts").document(postId)
            try await postRef.updateData([
                "likeCount": FieldValue.increment(Int64(-1))
            ])
            
            return true
        } catch {
            print("Firestore unlikePost error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    // MARK: - Comments
    
    /// Fetch comments for a post
    func fetchComments(postId: String) async -> [Comment] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("comments")
                .whereField("postId", isEqualTo: postId)
                .order(by: "timestamp", descending: false)
                .getDocuments()
            
            let comments: [Comment] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                guard let postId = data["postId"] as? String,
                      let authorId = data["authorId"] as? String,
                      let authorUsername = data["authorUsername"] as? String,
                      let text = data["text"] as? String,
                      let timestamp = data["timestamp"] as? Timestamp else {
                    return nil
                }
                
                return Comment(
                    id: doc.documentID,
                    postId: postId,
                    authorId: authorId,
                    authorUsername: authorUsername,
                    text: text,
                    timestamp: timestamp.dateValue()
                )
            }
            
            return comments
        } catch {
            print("Firestore fetchComments error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    /// Add a comment to a post
    func addComment(postId: String, userId: String, username: String, text: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let commentData: [String: Any] = [
                "postId": postId,
                "authorId": userId,
                "authorUsername": username,
                "text": text,
                "timestamp": Timestamp(date: Date())
            ]
            _ = try await db.collection("comments").addDocument(data: commentData)
            
            // Increment comment count on post
            let postRef = db.collection("posts").document(postId)
            try await postRef.updateData([
                "commentCount": FieldValue.increment(Int64(1))
            ])
            
            return true
        } catch {
            print("Firestore addComment error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    /// Delete a comment (only by the author)
    func deleteComment(commentId: String, postId: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            try await db.collection("comments").document(commentId).delete()
            
            // Decrement comment count on post
            let postRef = db.collection("posts").document(postId)
            try await postRef.updateData([
                "commentCount": FieldValue.increment(Int64(-1))
            ])
            
            return true
        } catch {
            print("Firestore deleteComment error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    /// Delete a post and its associated likes and comments
    func deletePost(postId: String, imageURL: String?) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            // Delete the post document
            try await db.collection("posts").document(postId).delete()
            
            // Delete associated likes
            let likesSnapshot = try await db.collection("likes")
                .whereField("postId", isEqualTo: postId)
                .getDocuments()
            for doc in likesSnapshot.documents {
                try await doc.reference.delete()
            }
            
            // Delete associated comments
            let commentsSnapshot = try await db.collection("comments")
                .whereField("postId", isEqualTo: postId)
                .getDocuments()
            for doc in commentsSnapshot.documents {
                try await doc.reference.delete()
            }
            
            // Delete image from Storage if URL exists
            #if canImport(FirebaseStorage)
            if let url = imageURL, url.contains("firebasestorage") {
                let storage = Storage.storage()
                let ref = storage.reference(forURL: url)
                try await ref.delete()
            }
            #endif
            
            return true
        } catch {
            print("Firestore deletePost error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    /// Fetch posts by a specific user
    func fetchUserPosts(userId: String) async -> [FeedPost] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("posts")
                .whereField("authorId", isEqualTo: userId)
                .order(by: "timestamp", descending: true)
                .getDocuments()
            
            let posts: [FeedPost] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                guard let imageURL = data["imageURL"] as? String,
                      let authorId = data["authorId"] as? String,
                      let authorUsername = data["authorUsername"] as? String,
                      let timestamp = data["timestamp"] as? Timestamp else {
                    return nil
                }
                
                var chainDots: [SavedChainDot]? = nil
                if let dotsData = data["chainDots"] as? [[String: Any]] {
                    chainDots = dotsData.compactMap { dotDict -> SavedChainDot? in
                        guard let image = dotDict["image"] as? String,
                              let length = dotDict["length"] as? Double,
                              let cost = dotDict["cost"] as? Double,
                              let sizeX = dotDict["sizeX"] as? Double,
                              let sizeY = dotDict["sizeY"] as? Double else {
                            return nil
                        }
                        return SavedChainDot(image: image, length: length, cost: cost, sizeX: sizeX, sizeY: sizeY)
                    }
                }
                
                return FeedPost(
                    id: doc.documentID,
                    imageURL: imageURL,
                    authorId: authorId,
                    authorUsername: authorUsername,
                    likeCount: data["likeCount"] as? Int ?? 0,
                    commentCount: data["commentCount"] as? Int ?? 0,
                    timestamp: timestamp.dateValue(),
                    caption: data["caption"] as? String,
                    chainDots: chainDots,
                    closureType: data["closureType"] as? String
                )
            }
            
            return posts
        } catch {
            print("Firestore fetchUserPosts error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    // MARK: - Post Creation
    
    /// Upload an image to Firebase Storage and return the download URL
    func uploadImage(data: Data) async -> String? {
        #if canImport(FirebaseStorage)
        let storage = Storage.storage()
        let fileName = "\(UUID().uuidString).jpg"
        let storageRef = storage.reference().child("posts/\(fileName)")
        
        do {
            _ = try await storageRef.putDataAsync(data)
            let downloadURL = try await storageRef.downloadURL()
            return downloadURL.absoluteString
        } catch {
            print("Firebase Storage upload error: \(error)")
            return nil
        }
        #else
        return nil
        #endif
    }
    
    /// Create a new post in Firestore
    func createPost(
        imageURL: String,
        caption: String?,
        authorId: String,
        authorUsername: String,
        chainDots: [SavedChainDot]?,
        closureType: String?
    ) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            var postData: [String: Any] = [
                "imageURL": imageURL,
                "authorId": authorId,
                "authorUsername": authorUsername,
                "likeCount": 0,
                "commentCount": 0,
                "timestamp": Timestamp(date: Date())
            ]
            
            if let caption = caption, !caption.isEmpty {
                postData["caption"] = caption
            }
            
            if let dots = chainDots {
                // Convert SavedChainDot array to Firestore-compatible format
                let dotsData = dots.map { dot -> [String: Any] in
                    return [
                        "image": dot.image,
                        "length": dot.length,
                        "cost": dot.cost,
                        "sizeX": dot.sizeX,
                        "sizeY": dot.sizeY
                    ]
                }
                postData["chainDots"] = dotsData
            }
            
            if let closure = closureType {
                postData["closureType"] = closure
            }
            
            _ = try await db.collection("posts").addDocument(data: postData)
            return true
        } catch {
            print("Firestore createPost error: \(error)")
            return false
        }
        #else
        return false
        #endif
    }
    
    // MARK: - Catalog Version
    
    /// Fetch the current catalog version from Firestore config
    func fetchCatalogVersion() async -> Int? {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let doc = try await db.collection("config").document("catalogVersion").getDocument(source: .server)
            return doc.data()?["version"] as? Int
        } catch {
            print("Firestore fetchCatalogVersion error: \(error)")
            return nil
        }
        #else
        return nil
        #endif
    }
    
    // MARK: - Product Catalog
    
    /// Fetch all products from Firestore
    func fetchProducts() async -> [Product] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("products").getDocuments(source: .server)
            
            let products: [Product] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                // Parse dots array
                let dotsData = data["dots"] as? [[String: Any]] ?? []
                let dots: [ProductDot] = dotsData.map { d in
                    ProductDot(
                        cost: d["cost"] as? Double,
                        image: d["image"] as? String,
                        sizeY: d["sizeY"] as? Double,
                        sizeX: d["sizeX"] as? Double,
                        length: d["length"] as? Double
                    )
                }
                
                // Parse size array
                let sizeData = data["size"] as? [[String: Any]]
                let sizes: [ProductSize]? = sizeData?.map { s in
                    ProductSize(
                        value: s["value"] as? String ?? "",
                        active: s["active"] as? Bool ?? true
                    )
                }
                
                return Product(
                    name: data["name"] as? String ?? "",
                    id: data["id"] as? Double ?? 0,
                    image: data["image"] as? [String] ?? [],
                    cost: data["cost"] as? Double ?? 0,
                    saleCost: data["saleCost"] as? Double ?? 0,
                    sale: data["sale"] as? Bool ?? false,
                    closure: data["closure"] as? String,
                    customize: data["customize"] as? Bool ?? false,
                    description1: data["description1"] as? String,
                    description2: data["description2"] as? String,
                    descriptionheader: data["descriptionheader"] as? String,
                    descriptionul1: data["descriptionul1"] as? String,
                    descriptionul2: data["descriptionul2"] as? String,
                    descriptionul3: data["descriptionul3"] as? String,
                    descriptionul4: data["descriptionul4"] as? String,
                    active: data["active"] as? Bool ?? true,
                    dots: dots,
                    productCategories: data["productCategories"] as? [String] ?? [],
                    size: sizes
                )
            }
            
            return products
        } catch {
            print("Firestore fetchProducts error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    // MARK: - Beads Catalog
    
    /// Fetch all beads from Firestore
    func fetchBeads() async -> [Bead] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("beads").getDocuments(source: .server)
            
            let beads: [Bead] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                return Bead(
                    length: data["length"] as? Double ?? 0,
                    special: data["special"] as? String ?? "",
                    name: data["name"] as? String ?? "",
                    image: data["image"] as? String ?? "",
                    imageEditor: data["imageEditor"] as? String ?? "",
                    cost: data["cost"] as? Double ?? 0,
                    sizeX: data["sizeX"] as? Double ?? 0,
                    sizeY: data["sizeY"] as? Double ?? 0,
                    active: data["active"] as? Bool ?? true,
                    gruppe: data["gruppe"] as? [String] ?? [],
                    order: data["order"] as? Int ?? 0,
                    categories: data["categories"] as? [String] ?? []
                )
            }
            
            return beads
        } catch {
            print("Firestore fetchBeads error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    /// Fetch all bead groups from Firestore
    func fetchBeadGroups() async -> [BeadGroup] {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("beadGroups").getDocuments(source: .server)
            
            let groups: [BeadGroup] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                
                // Parse embedded beads array
                let beadsData = data["beads"] as? [[String: Any]] ?? []
                let beads: [Bead] = beadsData.map { b in
                    Bead(
                        length: b["length"] as? Double ?? 0,
                        special: b["special"] as? String ?? "",
                        name: b["name"] as? String ?? "",
                        image: b["image"] as? String ?? "",
                        imageEditor: b["imageEditor"] as? String ?? "",
                        cost: b["cost"] as? Double ?? 0,
                        sizeX: b["sizeX"] as? Double ?? 0,
                        sizeY: b["sizeY"] as? Double ?? 0,
                        active: b["active"] as? Bool ?? true,
                        gruppe: b["gruppe"] as? [String] ?? [],
                        order: b["order"] as? Int ?? 0,
                        categories: b["categories"] as? [String] ?? []
                    )
                }
                
                return BeadGroup(
                    name: data["name"] as? String ?? "",
                    image: data["image"] as? String ?? "",
                    beads: beads
                )
            }
            
            return groups
        } catch {
            print("Firestore fetchBeadGroups error: \(error)")
            return []
        }
        #else
        return []
        #endif
    }
    
    // MARK: - Storage URL Helper
    
    /// Get a Firebase Storage download URL for a given storage path
    func storageDownloadURL(path: String) async -> URL? {
        #if canImport(FirebaseStorage)
        let storage = Storage.storage()
        let ref = storage.reference().child(path)
        
        do {
            return try await ref.downloadURL()
        } catch {
            print("Firebase Storage URL error for \(path): \(error)")
            return nil
        }
        #else
        return nil
        #endif
    }
    // MARK: - Store Credits
    
    /// Holt den aktuellen Store Credit Kontostand (in €) für einen Benutzer
    func fetchStoreCredits(userId: String) async -> Double {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        
        do {
            let snapshot = try await db.collection("storeCredits")
                .whereField("userId", isEqualTo: userId)
                .whereField("used", isEqualTo: false)
                .getDocuments()
            
            var totalAmount: Double = 0
            for document in snapshot.documents {
                if let amount = document.data()["amount"] as? Double {
                    totalAmount += amount
                } else if let amountInt = document.data()["amount"] as? Int {
                    totalAmount += Double(amountInt)
                }
            }
            return totalAmount
        } catch {
            print("Firestore fetchStoreCredits error: \(error)")
            return 0.0
        }
        #else
        return 0.0
        #endif
    }
}
