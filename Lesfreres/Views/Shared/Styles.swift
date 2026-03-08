//
//  Styles.swift
//  Lesfreres
//
//  Shared button and card styles mit Haptic und Touch-Feedback.
//

import SwiftUI

// MARK: - Primary Button Style

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("CourierNewPSMT", size: 16))
            .frame(maxWidth: .infinity)
            .frame(minHeight: DesignTokens.minTouchHeight)
            .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusButton))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusButton)
                    .stroke(Color.brandPrimary, lineWidth: 2)
            )
            .foregroundStyle(Color.brandInverted)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Secondary Button Style

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("CourierNewPSMT", size: 16))
            .frame(maxWidth: .infinity)
            .frame(minHeight: DesignTokens.minTouchHeight)
            .background(Color.brandBackground, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusButton))
            .foregroundStyle(Color.brandPrimary)
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusButton)
                    .stroke(Color.brandPrimary, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Category Pill Style (horizontal scroll)

struct CategoryPillStyle: ButtonStyle {
    var isSelected: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("CourierNewPSMT", size: 15))
            .padding(.horizontal, DesignTokens.paddingMedium)
            .padding(.vertical, DesignTokens.paddingSmall)
            .background(
                isSelected ? Color.brandPrimary : Color.brandBackground,
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .stroke(Color.brandPrimary, lineWidth: 2)
            )
            .foregroundStyle(isSelected ? Color.brandInverted : Color.brandPrimary)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Card Style Modifier

struct CardStyleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(DesignTokens.paddingMedium)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.brandSecondaryBackground, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                    .stroke(Color.brandPrimary, lineWidth: 2)
            )
    }
}


// MARK: - Branded Background

struct BrandedBackgroundModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    
    func body(content: Content) -> some View {
        ZStack {
            // Base background color (Pure black in dark mode, slight off-white in light)
            (colorScheme == .dark ? Color.black : Color(white: 0.98))
                .ignoresSafeArea()
            
            // Background Tile Pattern
            if let bgImage = ImageLoader.loadPlatformImage(named: "background.jpg", subdirectory: "Resources/images/startPage") {
                #if os(macOS)
                Image(nsImage: bgImage)
                    .resizable(resizingMode: .tile)
                    .modifier(BackgroundPatternModifier(colorScheme: colorScheme))
                    .ignoresSafeArea()
                #else
                Image(uiImage: bgImage)
                    .resizable(resizingMode: .tile)
                    .modifier(BackgroundPatternModifier(colorScheme: colorScheme))
                    .ignoresSafeArea()
                #endif
            }
            
            content
        }
    }
}

struct BackgroundPatternModifier: ViewModifier {
    var colorScheme: ColorScheme
    func body(content: Content) -> some View {
        if colorScheme == .dark {
            content
                .colorInvert() // White BG -> Black, Black Text -> White
                .opacity(0.9) // Stronger pattern for dark mode
                .blendMode(.screen) // More visible on black background
        } else {
            content
                .opacity(0.85) // Slightly softer to not clash with text
                .blendMode(.multiply) // Black text darkens the white BG
        }
    }
}

// MARK: - Glassmorphic Card Modifier

struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                    .fill(Color.primary.opacity(0.1))
            }
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                    .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
            )
    }
}

extension View {
    func brandedBackground() -> some View {
        modifier(BrandedBackgroundModifier())
    }
    
    func cardStyle() -> some View {
        modifier(CardStyleModifier())
    }
    
    func glassCardBackground() -> some View {
        modifier(GlassCardModifier())
    }
}
