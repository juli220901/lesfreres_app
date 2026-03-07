//
//  HomeView.swift
//  Lesfreres
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignTokens.paddingLarge) {
                    VStack(alignment: .leading, spacing: DesignTokens.paddingSmall) {
                        Text("Les Freres")
                            .font(.largeTitle.bold())
                        Text("Dein personalisierter Schmuck – jetzt als App.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: DesignTokens.paddingMedium) {
                        NavigationLink(destination: ShopRootView()) {
                            HomeActionCard(title: "Shop entdecken", subtitle: "Produkte ansehen und auswählen", systemImage: "bag")
                        }
                        .simultaneousGesture(TapGesture().onEnded { Haptics.tap() })

                        NavigationLink(destination: EditorView()) {
                            HomeActionCard(title: "Kette gestalten", subtitle: "Editor mit Touch-Optimierung", systemImage: "wand.and.stars")
                        }
                        .simultaneousGesture(TapGesture().onEnded { Haptics.tap() })
                    }
                }
                .padding(DesignTokens.paddingMedium)
            }
            .navigationTitle("Home")
        }
    }
}

private struct HomeActionCard: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack(spacing: DesignTokens.paddingMedium) {
            Image(systemName: systemImage)
                .font(.system(size: 28, weight: .semibold))
                .frame(width: 52, height: 52)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusImage))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .frame(minHeight: DesignTokens.minCardRowHeight)
        .padding(DesignTokens.paddingMedium)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
    }
}
