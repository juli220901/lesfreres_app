//
//  EditorToolbarView.swift
//  Lesfreres
//

import SwiftUI

struct EditorToolbarView: View {
    @EnvironmentObject private var editorStore: EditorStore
    @State private var showDeleteConfirmation = false

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Stepper("Anzahl: \(editorStore.insertCount)", value: $editorStore.insertCount, in: 1...10)
                
                if !editorStore.chainDesign.dots.isEmpty {
                    Button(action: {
                        Haptics.tap()
                        showDeleteConfirmation = true
                    }) {
                        Image(systemName: "trash")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.red)
                            .frame(width: 32, height: 32)
                            .background(Color.red.opacity(0.1), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))
                }
            }

            Picker("Verschluss", selection: $editorStore.chainDesign.closureType) {
                ForEach(ClosureType.allCases) { closure in
                    Text(closure.rawValue.capitalized).tag(closure)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, DesignTokens.paddingMedium)
        .background(Color.brandSecondaryBackground, in: RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard).stroke(Color.brandPrimary, lineWidth: 2))
        .alert("Kette löschen?", isPresented: $showDeleteConfirmation) {
            Button("Abbrechen", role: .cancel) {}
            Button("Löschen", role: .destructive) {
                withAnimation {
                    editorStore.clearChain()
                }
            }
        } message: {
            Text("Möchtest du wirklich alle Perlen entfernen?")
        }
        .animation(.default, value: editorStore.chainDesign.dots.isEmpty)
    }
}
