//
//  EmptyStateView.swift
//  Lesfreres
//

import SwiftUI

struct EmptyStateView: View {
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: DesignTokens.paddingMedium) {
            Image(systemName: "sparkles")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignTokens.paddingLarge)

            if let actionTitle, let action {
                Button(actionTitle) {
                    Haptics.tap()
                    action()
                }
                .buttonStyle(SecondaryButtonStyle())
                .frame(maxWidth: 200)
                .padding(.top, DesignTokens.paddingSmall)
            }
        }
        .padding(DesignTokens.paddingLarge)
    }
}
