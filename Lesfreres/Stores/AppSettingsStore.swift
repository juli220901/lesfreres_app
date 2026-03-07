//
//  AppSettingsStore.swift
//  Lesfreres
//

import SwiftUI
import Combine

final class AppSettingsStore: ObservableObject {
    /// Beim Start wird geprüft ob Xcode eine CHECKOUT_BASE_URL-Variable gesetzt hat
    /// (Xcode: Edit Scheme → Run → Arguments → Environment Variables).
    /// Falls ja, wird diese verwendet – ideal zum lokalen Testen gegen localhost oder den Test-Branch.
    /// Im normalen App-Betrieb (ohne Xcode-Variable) greift die gespeicherte/Default-URL.
    @AppStorage("checkout_base_url") var checkoutBaseURL: String = {
        if let override = ProcessInfo.processInfo.environment["CHECKOUT_BASE_URL"], !override.isEmpty {
            return override
        }
        return "https://test.d3995srhy0ykxf.amplifyapp.com"
        //https://lesfreres.com
    }()
}