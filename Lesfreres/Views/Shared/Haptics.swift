//
//  Haptics.swift
//  Lesfreres
//

import SwiftUI

#if os(iOS)
import UIKit
#endif

enum Haptics {
    static func tap() {
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        #endif
    }
}
