//
//  LoginView.swift
//  Lesfreres
//

import SwiftUI
import AuthenticationServices
import CryptoKit

struct LoginView: View {
    @EnvironmentObject private var authStore: AuthStore
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    @State private var currentNonce: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: DesignTokens.paddingLarge) {
                // Header
                VStack(spacing: DesignTokens.paddingSmall) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.secondary)
                    
                    Text("Einloggen")
                        .font(.custom("CourierNewPS-BoldMT", size: 34))
                    
                    Text("Melden Sie sich an, um Ihre Ketten zu speichern")
                        .font(.custom("CourierNewPSMT", size: 15))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, DesignTokens.paddingLarge)
                
                // Input Fields
                VStack(spacing: DesignTokens.paddingMedium) {
                    TextField("E-Mail", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    SecureField("Passwort", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.password)
                    
                    // Password Reset Button
                    if authStore.showResetPassword {
                        HStack {
                            Spacer()
                            Button {
                                Task {
                                    await authStore.resetPassword(email: email)
                                }
                            } label: {
                                Text("Passwort vergessen?")
                                    .font(.footnote)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Error Message
                if let errorMessage = authStore.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Login Button
                Button {
                    Task {
                        await authStore.login(email: email, password: password)
                    }
                } label: {
                    if authStore.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Einloggen")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(email.isEmpty || password.isEmpty || authStore.isLoading)
                
                // Removed Password Reset from here
                
                // Resend Verification Email Button
                if authStore.showResendVerificationEmail {
                    Button {
                        Task {
                            await authStore.resendVerificationEmail(email: email, password: password)
                        }
                    } label: {
                        Text("Bestätigungs-E-Mail erneut senden")
                            .font(.footnote)
                    }
                    .padding(.top, DesignTokens.paddingSmall)
                }
                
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
                    SignInWithAppleButton(.signIn) { request in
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
                                }
                            }
                        case .failure(let error):
                            print("Apple Sign-In failed: \(error)")
                        }
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .frame(maxWidth: 375)
                    .cornerRadius(8)
                }
                .padding(.horizontal)
                
                // Register Link
                Button {
                    showRegister = true
                } label: {
                    Text("Noch kein Konto? Jetzt registrieren")
                        .font(.footnote)
                }
                .padding(.top, DesignTokens.paddingSmall)
                
                // Privacy Note
                Text("Durch die Anmeldung stimmen Sie unserer Datenschutzerklärung zu.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.bottom, DesignTokens.paddingLarge)
                
                // Info Link
                NavigationLink {
                    InfoPagesView()
                } label: {
                    Label("Rechtliches & Info", systemImage: "info.circle")
                        .font(.footnote)
                }
                .padding(.bottom, DesignTokens.paddingLarge)
            }
            .animation(.default, value: authStore.showResetPassword)
            .animation(.default, value: authStore.showResendVerificationEmail)
        }
        .sheet(isPresented: $showRegister) {
            RegisterView()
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
    LoginView()
        .environmentObject(AuthStore())
}
