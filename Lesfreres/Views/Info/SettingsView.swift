//
//  SettingsView.swift
//  Lesfreres
//

import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var showProductImporter = false
    @State private var showBeadImporter = false
    @State private var showImagesImporter = false
    @State private var importMessage: String?

    var body: some View {
        Form {
            Section("Checkout") {
                Picker("Umgebung", selection: $settingsStore.checkoutBaseURL) {
                    Text("🟢 Produktion")
                        .tag("https://www.lesfreres.de")
                    Text("🧪 Test")
                        .tag("https://test.d3995srhy0ykxf.amplifyapp.com")
                }
                .pickerStyle(.segmented)
                
                Text(settingsStore.checkoutBaseURL)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Section("Datenimport") {
                Button("Produkte JSON importieren") {
                    showProductImporter = true
                }
                Button("Perlen TS importieren") {
                    showBeadImporter = true
                }
                #if os(macOS)
                Button("Bilder-Ordner importieren") {
                    showImagesImporter = true
                }
                #endif
                if let importMessage {
                    Text(importMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                #if os(macOS)
                Text("Bilder in: \(AppFileManager.imagesURL.path)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                #endif
            }
        }
        .navigationTitle("Einstellungen")
        .fileImporter(isPresented: $showProductImporter, allowedContentTypes: [.json]) { result in
            importFile(result: result, targetName: "produkte", ext: "json")
        }
        .fileImporter(isPresented: $showBeadImporter, allowedContentTypes: [.plainText]) { result in
            importFile(result: result, targetName: "perlen", ext: "ts")
        }
        #if os(macOS)
        .fileImporter(isPresented: $showImagesImporter, allowedContentTypes: [.folder]) { result in
            importImages(result: result)
        }
        #endif
    }

    private func importFile(result: Result<URL, Error>, targetName: String, ext: String) {
        do {
            let url = try result.get()
            let data = try Data(contentsOf: url)
            let destination = AppFileManager.urlForImportedResource(named: targetName, ext: ext)
            try data.write(to: destination, options: .atomic)
            importMessage = "\(targetName).\(ext) importiert."
        } catch {
            importMessage = "Import fehlgeschlagen: \(error.localizedDescription)"
        }
    }

    #if os(macOS)
    private func importImages(result: Result<URL, Error>) {
        do {
            let url = try result.get()
            try AppFileManager.importImages(from: url)
            importMessage = "Bilder importiert."
        } catch {
            importMessage = "Bilder-Import fehlgeschlagen: \(error.localizedDescription)"
        }
    }
    #endif
}

private struct URLKeyboardModifier: ViewModifier {
    func body(content: Content) -> some View {
        #if os(iOS)
        content.keyboardType(.URL)
        #else
        content
        #endif
    }
}
