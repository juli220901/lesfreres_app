//
//  UserSettingsView.swift
//  Lesfreres
//

import SwiftUI

struct UserSettingsView: View {
    @EnvironmentObject private var authStore: AuthStore
    @Environment(\.dismiss) private var dismiss
    
    // Username editing
    @State private var editedUsername = ""
    @State private var isUsernameAvailable: Bool?
    @State private var isCheckingUsername = false
    @State private var isSavingUsername = false
    @State private var usernameCheckTask: Task<Void, Never>?
    @State private var showUsernameSaved = false
    
    // Password reset
    @State private var showResetAlert = false
    
    // Account deletion
    @State private var showDeleteConfirmation = false
    @State private var showDeleteErrorAlert = false
    
    var body: some View {
        List {
            // Username Section
            Section {
                HStack {
                    TextField("Benutzername", text: $editedUsername)
                        .textContentType(.username)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .onChange(of: editedUsername) { _, newValue in
                            checkUsernameAvailability(newValue)
                        }
                    
                    // Availability indicator
                    if isCheckingUsername {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else if let available = isUsernameAvailable, !editedUsername.isEmpty && editedUsername != authStore.currentUser?.username {
                        Image(systemName: available ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(available ? .green : .red)
                    }
                }
                
                Button {
                    saveUsername()
                } label: {
                    HStack {
                        if isSavingUsername {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                        Text("Benutzername speichern")
                            .font(.custom("CourierNewPS-BoldMT", size: 15))
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(editedUsername.isEmpty || editedUsername.count < 3 || isUsernameAvailable != true || isSavingUsername || editedUsername == authStore.currentUser?.username)
            } header: {
                Text("Profil")
            } footer: {
                Text("Min. 3 Zeichen. Wird bei deinen Kommentaren und Likes angezeigt.")
            }
            
            // Password Section
            Section {
                Button {
                    Task {
                        if let email = authStore.currentUser?.email {
                            await authStore.resetPassword(email: email)
                            showResetAlert = true
                        }
                    }
                } label: {
                    Text("Passwort ändern (E-Mail)")
                        .font(.custom("CourierNewPS-BoldMT", size: 15))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle())
            } header: {
                Text("Sicherheit")
            } footer: {
                Text("Wir senden dir eine E-Mail mit einem Link zum Zurücksetzen deines Passworts.")
            }
            
            // Delete Account Section
            Section {
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    HStack {
                        if authStore.isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                        Text("Account löschen")
                            .font(.custom("CourierNewPS-BoldMT", size: 15))
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .disabled(authStore.isLoading)
            } header: {
                Text("Gefahrenzone")
            } footer: {
                Text("Wenn du deinen Account löschst, werden alle deine Daten unwiderruflich gelöscht. Dies kann nicht rückgängig gemacht werden.")
            }
        }
        .brandedBackground()
        .scrollContentBackground(.hidden)
        .navigationTitle("Einstellungen")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let currentUsername = authStore.currentUser?.username {
                editedUsername = currentUsername
            }
        }
        .alert("Gespeichert", isPresented: $showUsernameSaved) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Dein Benutzername wurde geändert.")
        }
        .alert("Information", isPresented: $showResetAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authStore.errorMessage ?? "E-Mail wurde gesendet.")
        }
        .alert("Account wirklich löschen?", isPresented: $showDeleteConfirmation) {
            Button("Abbrechen", role: .cancel) {}
            Button("Löschen", role: .destructive) {
                Task {
                    await authStore.deleteAccount()
                    if authStore.errorMessage != nil {
                        showDeleteErrorAlert = true
                    } else {
                        dismiss()
                    }
                }
            }
        } message: {
            Text("Möchtest du deinen Account wirklich unwiderruflich löschen? Alle deine Daten gehen verloren.")
        }
        .alert("Fehler beim Löschen", isPresented: $showDeleteErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authStore.errorMessage ?? "Ein unbekannter Fehler ist aufgetreten.")
        }
    }
    
    private func checkUsernameAvailability(_ username: String) {
        usernameCheckTask?.cancel()
        
        guard !username.isEmpty, username != authStore.currentUser?.username else {
            isUsernameAvailable = nil
            isCheckingUsername = false
            return
        }
        
        guard username.count >= 3 else {
            isUsernameAvailable = nil
            isCheckingUsername = false
            return
        }
        
        isCheckingUsername = true
        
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
    
    private func saveUsername() {
        guard let userId = authStore.currentUser?.uid else { return }
        isSavingUsername = true
        
        Task {
            let success = await FirebaseService.shared.saveUserProfile(uid: userId, username: editedUsername)
            
            if success {
                let newUsername = await FirebaseService.shared.fetchUsername(uid: userId)
                
                await MainActor.run {
                    if let user = authStore.currentUser {
                        authStore.currentUser = AuthUser(
                            uid: user.uid,
                            email: user.email,
                            displayName: user.displayName,
                            username: newUsername
                        )
                    }
                    showUsernameSaved = true
                    isUsernameAvailable = nil
                }
            }
            
            await MainActor.run {
                isSavingUsername = false
            }
        }
    }
}

#Preview {
    UserSettingsView()
        .environmentObject(AuthStore())
}
