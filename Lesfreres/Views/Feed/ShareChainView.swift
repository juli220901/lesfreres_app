//
//  ShareChainView.swift
//  Lesfreres
//
//  View for sharing a saved chain to the feed with an image and caption.
//

import SwiftUI
import PhotosUI

struct ShareChainView: View {
    @EnvironmentObject private var authStore: AuthStore
    @Environment(\.dismiss) private var dismiss
    
    let chain: SavedChain
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var caption = ""
    @State private var isUploading = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DesignTokens.paddingLarge) {
                    // Image Picker Section
                    imagePickerSection
                    
                    // Caption Section
                    captionSection
                    
                    // Chain Preview
                    chainPreviewSection
                    
                    // Upload Button
                    uploadButton
                }
                .padding()
            }
            .navigationTitle("Kette teilen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
            }
            .alert("Fehler", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private var imagePickerSection: some View {
        VStack(spacing: DesignTokens.paddingSmall) {
            if let imageData = selectedImageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 250)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard))
            }
            
            PhotosPicker(
                selection: $selectedItem,
                matching: .images,
                photoLibrary: .shared()
            ) {
                Label(
                    selectedImageData == nil ? "Foto auswählen" : "Anderes Foto",
                    systemImage: "photo.on.rectangle"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .onChange(of: selectedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }
        }
    }
    
    private var captionSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.paddingSmall) {
            Text("Beschreibung")
                .font(.headline)
            
            TextField("Erzähle etwas über deine Kette...", text: $caption, axis: .vertical)
                .lineLimit(3...6)
                .textFieldStyle(.roundedBorder)
        }
    }
    
    private var chainPreviewSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.paddingSmall) {
            Text("Kette: \(chain.name)")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(chain.dots.enumerated()), id: \.offset) { _, dot in
                        RemoteImageView(fileName: dot.image, storageFolder: "beads")
                            .frame(width: dot.sizeX * 25, height: dot.sizeY * 25)
                    }
                }
                .padding(.vertical, DesignTokens.paddingSmall)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.cornerRadiusCard)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
            
            Text("Diese Perlen werden im Post gespeichert. Andere können sie öffnen!")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    private var uploadButton: some View {
        Button {
            uploadPost()
        } label: {
            HStack {
                if isUploading {
                    ProgressView()
                        .tint(.white)
                }
                Text(isUploading ? "Wird hochgeladen..." : "Post teilen")
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(selectedImageData == nil || isUploading)
    }
    
    private func uploadPost() {
        guard let imageData = selectedImageData,
              let userId = authStore.currentUser?.uid,
              let username = authStore.currentUser?.username ?? authStore.currentUser?.displayName else {
            errorMessage = "Bitte melde dich an."
            showError = true
            return
        }
        
        isUploading = true
        
        Task {
            // 1. Upload image
            guard let imageURL = await FirebaseService.shared.uploadImage(data: imageData) else {
                await MainActor.run {
                    errorMessage = "Bild konnte nicht hochgeladen werden."
                    showError = true
                    isUploading = false
                }
                return
            }
            
            // 2. Create post
            let success = await FirebaseService.shared.createPost(
                imageURL: imageURL,
                caption: caption.isEmpty ? nil : caption,
                authorId: userId,
                authorUsername: username,
                chainDots: chain.dots,
                closureType: chain.closure
            )
            
            await MainActor.run {
                if success {
                    dismiss()
                } else {
                    errorMessage = "Post konnte nicht erstellt werden."
                    showError = true
                }
                isUploading = false
            }
        }
    }
}
