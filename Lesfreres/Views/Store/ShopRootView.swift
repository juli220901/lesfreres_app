//
//  ShopRootView.swift
//  Lesfreres
//

import SwiftUI

struct ShopRootView: View {
    @EnvironmentObject private var productStore: ProductStore
    @State private var selectedCategory: String?
    @State private var selectedColor: String?

    var body: some View {
        Group {
            if isPadOrMac {
                NavigationSplitView {
                    List {
                        Section("Kategorie") {
                            HStack {
                                Text("Alle")
                                if selectedCategory == nil {
                                    Spacer()
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { selectedCategory = nil }
                            ForEach(productStore.categories, id: \.self) { category in
                                HStack {
                                    Text(category)
                                    if selectedCategory == category {
                                        Spacer()
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.tint)
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture { selectedCategory = category }
                            }
                        }
                        Section("Farbe") {
                            HStack {
                                Text("Alle")
                                if selectedColor == nil {
                                    Spacer()
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { selectedColor = nil }
                            ForEach(productStore.colors, id: \.self) { color in
                                HStack {
                                    Text(color)
                                    if selectedColor == color {
                                        Spacer()
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.tint)
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture { selectedColor = color }
                            }
                        }
                    }
                    .navigationTitle("Filter")
                } detail: {
                    ProductListView(category: selectedCategory, color: selectedColor)
                        .brandedBackground()
                }
            } else {
                NavigationStack {
                    ProductListView(category: selectedCategory, color: selectedColor)
                        .toolbar {
                            Menu {
                                Button {
                                    selectedCategory = nil
                                } label: {
                                    if selectedCategory == nil {
                                        Label("Alle", systemImage: "checkmark")
                                    } else {
                                        Text("Alle")
                                    }
                                }
                                ForEach(productStore.categories, id: \.self) { category in
                                    Button {
                                        selectedCategory = category
                                    } label: {
                                        if selectedCategory == category {
                                            Label(category, systemImage: "checkmark")
                                        } else {
                                            Text(category)
                                        }
                                    }
                                }
                            } label: {
                                Text("Kategorie: \(selectedCategory ?? "Alle")")
                            }
                            Menu {
                                Button {
                                    selectedColor = nil
                                } label: {
                                    if selectedColor == nil {
                                        Label("Alle", systemImage: "checkmark")
                                    } else {
                                        Text("Alle")
                                    }
                                }
                                ForEach(productStore.colors, id: \.self) { color in
                                    Button {
                                        selectedColor = color
                                    } label: {
                                        if selectedColor == color {
                                            Label(color, systemImage: "checkmark")
                                        } else {
                                            Text(color)
                                        }
                                    }
                                }
                            } label: {
                                Text("Farbe: \(selectedColor ?? "Alle")")
                            }
                        }
                        .brandedBackground()
                }
            }
        }
    }

    private var isPadOrMac: Bool {
        #if os(macOS)
        true
        #else
        UIDevice.current.userInterfaceIdiom == .pad
        #endif
    }
}
