//
//  LesfreresApp.swift
//  Lesfreres
//
//  Created by Julius Großmann on 02.02.26.
//

import SwiftUI

@main
struct LesfreresApp: App {
    @StateObject private var appState: AppState

    init() {
        // Configure Firebase BEFORE creating AppState (which contains AuthStore)
        FirebaseService.shared.configureIfNeeded()
        
        // Now it's safe to create AppState with AuthStore
        _appState = StateObject(wrappedValue: AppState())
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(appState)
                    .environmentObject(appState.productStore)
                    .environmentObject(appState.cartStore)
                    .environmentObject(appState.editorStore)
                    .environmentObject(appState.settingsStore)
                    .environmentObject(appState.authStore)
                    .task {
                        await appState.loadCatalog()
                    }
                
                // Splash screen overlay – shown until all data + images are loaded
                if !appState.isFullyLoaded {
                    SplashScreenView()
                        .transition(.opacity)
                        .zIndex(999)
                }
            }
            .animation(.easeOut(duration: 0.5), value: appState.isFullyLoaded)
        }
    }
}

// MARK: - Splash Screen

private struct SplashScreenView: View {
    @State private var logoScale: CGFloat = 0.85
    @State private var logoOpacity: Double = 0.0
    
    var body: some View {
        ZStack {
            // Background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Logo
                ImageLoader.loadImage(named: "Logo.png", subdirectory: "Resources/images/startPage")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                
                // Subtle loading indicator
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.gray)
                    .scaleEffect(0.9)
                    .opacity(logoOpacity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
        }
    }
}
