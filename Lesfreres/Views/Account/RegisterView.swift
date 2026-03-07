//
//  RegisterView.swift
//  Lesfreres
//

import SwiftUI
import AuthenticationServices
import CryptoKit

struct RegisterView: View {
    @EnvironmentObject private var authStore: AuthStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var username = ""
    @State private var isUsernameAvailable: Bool?
    @State private var isCheckingUsername = false
    @State private var usernameCheckTask: Task<Void, Never>?
    @State private var localError: String?
    @State private var currentNonce: String?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DesignTokens.paddingLarge) {
                    // Header
                    VStack(spacing: DesignTokens.paddingSmall) {
                        Image(systemName: "person.badge.plus.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.secondary)
                        
                        Text("Account erstellen")
                            .font(.largeTitle.bold())
                        
                        Text("Registrieren Sie sich, um Ihre Ketten zu speichern")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, DesignTokens.paddingLarge)
                    
                    // Input Fields
                    VStack(spacing: DesignTokens.paddingMedium) {
                        // Username Field with availability indicator
                        HStack {
                            TextField("Benutzername", text: $username)
                                .textFieldStyle(.roundedBorder)
                                .textContentType(.username)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .onChange(of: username) { _, newValue in
                                    checkUsernameAvailability(newValue)
                                }
                            
                            // Availability indicator
                            if isCheckingUsername {
                                ProgressView()
                                    .scaleEffect(0.8)
                            } else if let available = isUsernameAvailable, !username.isEmpty {
                                Image(systemName: available ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundStyle(available ? .green : .red)
                            }
                        }
                        
                        TextField("E-Mail", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        
                        SecureField("Passwort", text: $password)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.newPassword)
                        
                        SecureField("Passwort bestätigen", text: $confirmPassword)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.newPassword)
                    }
                    .padding(.horizontal)
                    
                    // Error Message
                    if let error = localError ?? authStore.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    // Register Button
                    Button {
                        register()
                    } label: {
                        if authStore.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Registrieren")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(email.isEmpty || password.isEmpty || confirmPassword.isEmpty || username.isEmpty || isUsernameAvailable != true || authStore.isLoading)
                    
                    // Divider
                    HStack {
                        Rectangle()
                            .fill(Color(.separator))
                            .frame(height: 1)
                        Text("oder")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Rectangle()
                            .fill(Color(.separator))
                            .frame(height: 1)
                    }
                    .padding(.horizontal)
                    
                    // Social Login Buttons
                    VStack(spacing: DesignTokens.paddingSmall) {
                        // Sign in with Apple
                        SignInWithAppleButton(.signUp) { request in
                            let nonce = randomNonceString()
                            currentNonce = nonce
                            request.requestedScopes = [.fullName, .email]
                            request.nonce = sha256(nonce)
                        } onCompletion: { result in
                            switch result {
                            case .success(let authorization):
                                if let nonce = currentNonce {
                                    Task {
                                        await authStore.handleAppleSignIn(authorization: authorization, nonce: nonce)
                                        if authStore.isLoggedIn {
                                            dismiss()
                                        }
                                    }
                                }
                            case .failure(let error):
                                print("Apple Sign-In failed: \(error)")
                            }
                        }
                        .signInWithAppleButtonStyle(.black)
                        .frame(height: 50)
                        .cornerRadius(8)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, DesignTokens.paddingLarge)
                }
            }
            .navigationTitle("Registrieren")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
            }
            .fullScreenCover(isPresented: $authStore.showRegistrationSuccess) {
                RegistrationSuccessView()
                    .onDisappear {
                        // Reset the state so it doesn't reappear
                        authStore.showRegistrationSuccess = false
                        // Dismiss the registration view fully once the success screen is closed
                        dismiss()
                    }
            }
        }
    }
    
    private func register() {
        localError = nil
        
        guard !username.isEmpty else {
            localError = "Bitte geben Sie einen Benutzernamen ein."
            return
        }
        
        guard username.count >= 3 else {
            localError = "Der Benutzername muss mindestens 3 Zeichen haben."
            return
        }
        
        guard password == confirmPassword else {
            localError = "Die Passwörter stimmen nicht überein."
            return
        }
        
        guard password.count >= 6 else {
            localError = "Das Passwort muss mindestens 6 Zeichen haben."
            return
        }
        
        Task {
            await authStore.register(email: email, password: password, username: username)
            if authStore.isLoggedIn {
                dismiss()
            }
        }
    }
    
    private func checkUsernameAvailability(_ username: String) {
        // Cancel any pending check
        usernameCheckTask?.cancel()
        
        // Reset state if empty
        guard !username.isEmpty else {
            isUsernameAvailable = nil
            isCheckingUsername = false
            return
        }
        
        // Minimum length check
        guard username.count >= 3 else {
            isUsernameAvailable = nil
            isCheckingUsername = false
            return
        }
        
        isCheckingUsername = true
        
        // Debounce: wait 500ms before checking
        usernameCheckTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            if Task.isCancelled { return }
            
            let available = await FirebaseService.shared.checkUsernameAvailable(username: username)
            
            if Task.isCancelled { return }
            
            await MainActor.run {
                isUsernameAvailable = available
                isCheckingUsername = false
            }
        }
    }
    
    // MARK: - Apple Sign-In Helpers
    
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        if errorCode != errSecSuccess {
            fatalError("Unable to generate nonce.")
        }
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        let nonce = randomBytes.map { byte in
            charset[Int(byte) % charset.count]
        }
        return String(nonce)
    }
    
    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        return hashedData.compactMap { String(format: "%02x", $0) }.joined()
    }
}

#Preview {
    RegisterView()
        .environmentObject(AuthStore())
}
