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
                            .font(.custom("CourierNewPS-BoldMT", size: 34))
                        Text("Dein personalisierter Schmuck – jetzt als App.")
                            .font(.custom("CourierNewPSMT", size: 15))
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
                .background(Color.brandSecondaryBackground, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusImage))
                .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusImage).stroke(Color.brandPrimary, lineWidth: 2))
                .foregroundStyle(Color.brandPrimary)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.custom("CourierNewPS-BoldMT", size: 17))
                Text(subtitle)
                    .font(.custom("CourierNewPSMT", size: 15))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .frame(minHeight: DesignTokens.minCardRowHeight)
        .padding(DesignTokens.paddingMedium)
        .background(Color.brandSecondaryBackground, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard).stroke(Color.brandPrimary, lineWidth: 2))
    }
}
