//
//  ContentView.swift
//  Lesfreres
//
//  Created by Julius Großmann on 02.02.26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var cartStore: CartStore
    @State private var showCartNotification = false
    @State private var previousCartCount = 0

    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: $appState.selectedTab) {
                AccountView()
                    .tabItem {
                        Label("Account", systemImage: "person.circle")
                    }
                    .tag(0)

                ShopRootView()
                    .tabItem {
                        Label("Shop", systemImage: "bag")
                    }
                    .tag(1)

                EditorView()
                    .tabItem {
                        Label("Editor", systemImage: "slider.horizontal.3")
                    }
                    .tag(2)

                CartView()
                    .tabItem {
                        Label("Warenkorb", systemImage: "cart")
                    }
                    .tag(3)

                FeedView()
                    .tabItem {
                        Label("Feed", systemImage: "photo.stack")
                    }
                    .tag(4)

            }
            .tint(Color.brandPrimary)
            
            // Cart notification banner
            if showCartNotification {
                cartNotificationBanner
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(100)
            }
        }
        .onChange(of: cartStore.totalQuantity) { oldValue, newValue in
            if newValue > previousCartCount {
                withAnimation(.spring()) {
                    showCartNotification = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        showCartNotification = false
                    }
                }
            }
            previousCartCount = newValue
        }
    }
    
    private var cartNotificationBanner: some View {
        HStack {
            Image(systemName: "cart.fill")
            Text("Warenkorb: \(cartStore.totalQuantity) Artikel")
                .font(.custom("CourierNewPS-BoldMT", size: 15))
        }
        .foregroundStyle(Color.brandInverted)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard).stroke(Color.brandPrimary, lineWidth: 2))
        .padding(.top, 60)
    }
}

#Preview {
    ContentView()
}

