//
//  InfoPagesView.swift
//  Lesfreres
//

import SwiftUI

struct InfoPagesView: View {
    @EnvironmentObject private var authStore: AuthStore
    private let pages = InfoPageContent.allPages

    var body: some View {
        List {
            Section("Info") {
                ForEach(pages) { page in
                    NavigationLink(page.title) {
                        InfoDetailView(page: page)
                    }
                    .simultaneousGesture(TapGesture().onEnded { Haptics.tap() })
                }
            }

            Section("App") {
                NavigationLink("Checkout-Einstellungen") {
                    SettingsView()
                }
                .simultaneousGesture(TapGesture().onEnded { Haptics.tap() })
            }
        }
        .brandedBackground()
        .scrollContentBackground(.hidden)
        .navigationTitle("Info")
    }
}

private struct InfoDetailView: View {
    let page: InfoPage

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignTokens.paddingLarge) {
                ForEach(Array(page.sections.enumerated()), id: \.element.id) { index, section in
                    sectionView(section, isFirst: index == 0)
                }
            }
            .padding(.horizontal, DesignTokens.paddingMedium)
            .padding(.vertical, DesignTokens.paddingMedium)
            .padding(.bottom, DesignTokens.paddingLarge)
        }
        .brandedBackground()
        .navigationTitle(page.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func sectionView(_ section: InfoSection, isFirst: Bool) -> some View {
        let isTitleOnly = section.paragraphs.isEmpty
        let isFooter = section.heading == nil && section.paragraphs.contains { $0.hasPrefix("©") }

        VStack(alignment: .leading, spacing: 10) {
            if let heading = section.heading, !heading.isEmpty {
                Text(heading)
                    .font(isFirst && isTitleOnly ? .title2.weight(.semibold) : .headline)
                    .foregroundStyle(.primary)
            }

            ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(isFooter ? .subheadline : .body)
                    .foregroundStyle(isFooter ? .tertiary : .secondary)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, isFooter ? DesignTokens.paddingSmall : DesignTokens.paddingSmall + 4)
        .padding(.horizontal, isFooter ? 0 : DesignTokens.paddingMedium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            isFooter ? Color.clear : Color.white.opacity(0.1),
            in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
        )
        .background {
            if !isFooter {
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                    .fill(.ultraThinMaterial)
            }
        }
        .overlay {
            if !isFooter {
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                    .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
            }
        }
    }
}
