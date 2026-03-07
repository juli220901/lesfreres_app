//
//  AuthStore.swift
//  Lesfreres
//

import Foundation
import Combine

#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

#if canImport(AuthenticationServices)
import AuthenticationServices
#endif

/// Manages authentication state for the app
@MainActor
final class AuthStore: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: AuthUser?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var showRegistrationSuccess: Bool = false
    @Published var showResendVerificationEmail: Bool = false
    @Published var showResetPassword: Bool = false
    
    private var authStateHandle: Any?
    
    init() {
        setupAuthStateListener()
    }
    
    deinit {
        #if canImport(FirebaseAuth)
        if let handle = authStateHandle as? AuthStateDidChangeListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
        #endif
    }
    
    private func setupAuthStateListener() {
        #if canImport(FirebaseAuth)
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                if let user = user, !user.isAnonymous {
                    // Check if email is verified before logging in
                    // We only enforce this for email providers (not Apple/Google if they were re-added)
                    if user.providerData.contains(where: { $0.providerID == "password" }) && !user.isEmailVerified {
                        self?.isLoggedIn = false
                        self?.currentUser = nil
                        return
                    }
                    
                    self?.isLoggedIn = true
                    // Fetch username from Firestore
                    let username = await FirebaseService.shared.fetchUsername(uid: user.uid)
                    self?.currentUser = AuthUser(
                        uid: user.uid,
                        email: user.email,
                        displayName: user.displayName,
                        username: username
                    )
                } else {
                    self?.isLoggedIn = false
                    self?.currentUser = nil
                }
            }
        }
        #endif
    }
    
    // MARK: - Email/Password Auth
    
    func login(email: String, password: String) async {
        #if canImport(FirebaseAuth)
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            
            // Refetch the user to ensure we have the latest isEmailVerified status
            try await result.user.reload()
            
            if !result.user.isEmailVerified {
                try Auth.auth().signOut()
                errorMessage = "Bitte bestätigen Sie zuerst Ihre E-Mail-Adresse. Prüfen Sie Ihren Posteingang."
                showResendVerificationEmail = true
            } else {
                showResendVerificationEmail = false
            }
        } catch let error as NSError {
            showResendVerificationEmail = false
            handleAuthError(error)
        }
        
        isLoading = false
        #endif
    }
    
    func resendVerificationEmail(email: String, password: String) async {
        #if canImport(FirebaseAuth)
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            try await result.user.sendEmailVerification()
            try Auth.auth().signOut()
            errorMessage = "Bestätigungs-E-Mail wurde erneut gesendet. Bitte prüfen Sie Ihren Spam-Ordner."
            showResendVerificationEmail = false
        } catch let error as NSError {
            handleAuthError(error)
        }
        
        isLoading = false
        #endif
    }
    
    func register(email: String, password: String) async {
        #if canImport(FirebaseAuth)
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            try await result.user.sendEmailVerification()
            errorMessage = "Konto erstellt. Bitte prüfen Sie Ihre E-Mails und bestätigen Sie Ihre Adresse."
        } catch let error as NSError {
            handleAuthError(error)
        }
        
        isLoading = false
        #endif
    }
    
    /// Register with email, password, and username
    func register(email: String, password: String, username: String) async {
        #if canImport(FirebaseAuth)
        isLoading = true
        errorMessage = nil
        
        // First check if username is available
        let isAvailable = await FirebaseService.shared.checkUsernameAvailable(username: username)
        guard isAvailable else {
            errorMessage = "Dieser Benutzername ist bereits vergeben."
            isLoading = false
            return
        }
        
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            
            // Send email verification
            try await result.user.sendEmailVerification()
            
            let success = await FirebaseService.shared.saveUserProfile(uid: result.user.uid, username: username)
            if !success {
                errorMessage = "Profil konnte nicht gespeichert werden."
            } else {
                // Show success screen instead of error message
                showRegistrationSuccess = true
            }
            
            // Log out immediately so the listener doesn't let them in
            try Auth.auth().signOut()
            
        } catch let error as NSError {
            handleAuthError(error)
        }
        
        isLoading = false
        #endif
    }
    
    func signOut() {
        #if canImport(FirebaseAuth)
        do {
            try Auth.auth().signOut()
        } catch {
            errorMessage = "Fehler beim Ausloggen."
        }
        #endif
    }
    
    // MARK: - Account Management
    
    func resetPassword(email: String) async {
        #if canImport(FirebaseAuth)
        isLoading = true
        errorMessage = nil
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            errorMessage = "E-Mail zum Zurücksetzen des Passworts wurde gesendet."
        } catch let error as NSError {
            handleAuthError(error)
        }
        isLoading = false
        #endif
    }
    
    func deleteAccount() async {
        #if canImport(FirebaseAuth)
        guard let user = Auth.auth().currentUser else { return }
        let uid = user.uid
        isLoading = true
        errorMessage = nil
        
        let usernameToRestore = self.currentUser?.username
        
        // 1. Delete user data from Firestore
        let dataDeleted = await FirebaseService.shared.deleteUserProfile(uid: uid)
        
        if dataDeleted {
            do {
                // 2. Delete user from Auth
                try await user.delete()
                self.isLoggedIn = false
                self.currentUser = nil
            } catch let error as NSError {
                // Profil wiederherstellen, falls das Löschen des Auth-Kontos fehlschlägt (z.B. requiresRecentLogin)
                if let username = usernameToRestore {
                    _ = await FirebaseService.shared.saveUserProfile(uid: uid, username: username)
                }
                handleAuthError(error)
            }
        } else {
            errorMessage = "Fehler beim Löschen der Benutzerdaten."
        }
        
        isLoading = false
        #endif
    }
    
    // MARK: - Sign in with Apple
    
    func handleAppleSignIn(authorization: ASAuthorization, nonce: String) async {
        #if canImport(FirebaseAuth)
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let appleIDToken = appleIDCredential.identityToken,
              let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
            errorMessage = "Apple Sign-In fehlgeschlagen."
            return
        }
        
        isLoading = true
        
        let credential = OAuthProvider.appleCredential(
            withIDToken: idTokenString,
            rawNonce: nonce,
            fullName: appleIDCredential.fullName
        )
        
        do {
            _ = try await Auth.auth().signIn(with: credential)
        } catch {
            errorMessage = "Apple Anmeldung fehlgeschlagen."
        }
        
        isLoading = false
        #endif
    }
    
    // MARK: - Error Handling
    
    private func handleAuthError(_ error: NSError) {
        #if canImport(FirebaseAuth)
        switch AuthErrorCode(rawValue: error.code) {
        case .requiresRecentLogin:
            errorMessage = "Aus Sicherheitsgründen müssen Sie sich erneut anmelden, um Ihr Konto zu löschen. Bitte loggen Sie sich aus und wieder ein."
        case .invalidEmail:
            errorMessage = "Ungültige E-Mail-Adresse."
        case .wrongPassword:
            errorMessage = "Falsches Passwort."
            showResetPassword = true
        case .userNotFound:
            errorMessage = "Kein Konto mit dieser E-Mail gefunden."
        case .emailAlreadyInUse:
            errorMessage = "Diese E-Mail wird bereits verwendet."
        case .weakPassword:
            errorMessage = "Das Passwort ist zu schwach."
        case .networkError:
            errorMessage = "Netzwerkfehler. Bitte überprüfen Sie Ihre Verbindung."
        default:
            errorMessage = "Anmeldung fehlgeschlagen. Bitte versuchen Sie es erneut."
            showResetPassword = true
        }
        #endif
    }
}

/// Simple user model for auth state
struct AuthUser: Identifiable {
    let uid: String
    let email: String?
    let displayName: String?
    let username: String?
    
    var id: String { uid }
}
