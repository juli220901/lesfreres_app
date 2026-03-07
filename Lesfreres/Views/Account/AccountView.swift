//
//  AccountView.swift
//  Lesfreres
//

import SwiftUI

/// Main container view for account functionality
/// Shows LoginView if not logged in, ProfileView if logged in
struct AccountView: View {
    @EnvironmentObject private var authStore: AuthStore
    
    var body: some View {
        Group {
            if authStore.isLoggedIn {
                ProfileView()
            } else {
                NavigationStack {
                    LoginView()
                        .navigationTitle("Account")
                        .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
    }
}

#Preview {
    AccountView()
        .environmentObject(AuthStore())
}
