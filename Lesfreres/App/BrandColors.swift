//
//  BrandColors.swift
//  Lesfreres
//
//  Semantic colors designed for the brand's brutalist aesthetic, adapting to Dark Mode.
//

import SwiftUI

extension Color {
    /// Deep black in light mode, harsh white in dark mode. Used for borders, primary buttons, and main text.
    static let brandPrimary = Color.primary
    
    /// Pure white in light mode, pure black in dark mode. Used for backgrounds.
    static let brandBackground = Color(.systemBackground)
    
    /// Slightly off-white in light mode, dark gray in dark mode.
    static let brandSecondaryBackground = Color(.secondarySystemGroupedBackground)
    
    /// Inverted primary color (White in light mode, Black in dark mode). Used for text on top of generic primary buttons.
    static let brandInverted = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? .black : .white
    })
}
