
//
//  EditorCanvasView.swift
//  Lesfreres
//

import SwiftUI
import UniformTypeIdentifiers
import ObjectiveC

struct EditorCanvasView: View {
    @EnvironmentObject private var editorStore: EditorStore
    @Binding var insertIndex: Int?
    @Binding var draggedBeadID: UUID?
    @State private var gestureScale: CGFloat = 1.0
    @State private var isDragging: Bool = false
    @State private var contentSize: CGSize = .zero
    
    private let baseSize: CGFloat = 44
    private let gapWidth: CGFloat = 30
    /// Höhe der Zone unterhalb der Kette: hier wird getriggert, Lücke öffnet sich, Kette bleibt sichtbar
    private let dropZoneExtensionBelow: CGFloat = 56
    private let headerApproxHeight: CGFloat = 90
    private let verticalSpacing: CGFloat = 0
    private let minZoom: Double = 0.4
    private let maxZoom: Double = 2.5

    // Clamp insertIndex to valid range
    private var validInsertIndex: Int? {
        guard let idx = insertIndex else { return nil }
        let maxIndex = editorStore.chainDesign.dots.count
        if idx < 0 || idx > maxIndex {
            return nil
        }
        return idx
    }

    /// Nutzt den gesamten verfügbaren Platz für die Kettenzeile (mehr Höhe beim Zoomen).
    private func chainRowHeight(in totalHeight: CGFloat) -> CGFloat {
        max(72, totalHeight - verticalSpacing - headerApproxHeight - dropZoneExtensionBelow)
    }

    /// Computed base size that includes zoom
    private var effectiveBaseSize: CGFloat {
        baseSize * editorStore.zoomScale * gestureScale
    }
    
    /// Computed gap width that includes zoom
    private var effectiveGapWidth: CGFloat {
        gapWidth * editorStore.zoomScale * gestureScale
    }
    
    var body: some View {
        GeometryReader { geo in
            let chainHeight = chainRowHeight(in: geo.size.height)
            VStack(alignment: .leading, spacing: verticalSpacing) {
                HStack {
                    Text("Länge: \(String(format: "%.1f cm", editorStore.chainDesign.length))")
                    Spacer()
                    Text("Preis: \(String(format: "%.2f €", editorStore.priceEstimate))")
                }
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal)
                .padding(.bottom, 6)

                VStack(spacing: 0) {
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal, showsIndicators: false) {
                            chainContentView(chainHeight: chainHeight, screenWidth: geo.size.width)
                        }
                        .frame(height: chainHeight + dropZoneExtensionBelow)
                        .contentShape(Rectangle())
                        .onChange(of: editorStore.lastAddedBeadID) { newID in
                            if let id = newID {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        proxy.scrollTo(id, anchor: .center)
                                    }
                                }
                            }
                        }
                    }
                    .simultaneousGesture(
                        MagnificationGesture()
                            .onChanged { value in
                                gestureScale = value
                            }
                            .onEnded { value in
                                editorStore.zoomScale = max(minZoom, min(maxZoom, editorStore.zoomScale * Double(value)))
                                gestureScale = 1.0
                            }
                    )
                }
                .frame(height: chainHeight + dropZoneExtensionBelow)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Color.white.opacity(0.001)
                    .onTapGesture {
                        insertIndex = nil
                    }
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Extracted Chain Content
    @ViewBuilder
    private func chainContentView(chainHeight: CGFloat, screenWidth: CGFloat) -> some View {
        HStack(spacing: -2 * editorStore.zoomScale * gestureScale) {
            // Closure image on the left
            let closureImage = editorStore.chainDesign.closureType == .gold ? "GoldClose.png" : "SilverClose.png"
            RemoteImageView(fileName: closureImage, storageFolder: "closer")
                .rotationEffect(.degrees(-90))
                .frame(height: effectiveBaseSize * 0.65)
                .padding(.trailing, 4 * editorStore.zoomScale * gestureScale)
            
            ForEach(Array(editorStore.chainDesign.dots.enumerated()), id: \.element.id) { index, dot in
                let width = effectiveBaseSize * dot.bead.sizeX
                let height = effectiveBaseSize * dot.bead.sizeY

                // Slot nimmt 0 Breite ein, Overlay = Perlenbreite + hohe Zone nach unten
                ChainDropSlotView(
                    slotWidth: width,
                    chainHeight: chainHeight,
                    dropZoneExtensionBelow: dropZoneExtensionBelow,
                    showGap: validInsertIndex == index,
                    gapWidth: effectiveGapWidth,
                    baseSize: effectiveBaseSize,
                    draggedBeadID: draggedBeadID,
                    onIndexChanged: {
                        isDragging = true
                        insertIndex = index
                    },
                    onDrop: { payload in
                        isDragging = false
                        insertIndex = nil
                        
                        if payload.hasPrefix("move:") {
                            let parts = payload.split(separator: ":")
                            if parts.count == 3 {
                                let uuidStr = String(parts[1])
                                if let uuid = UUID(uuidString: uuidStr),
                                   let existingIndex = editorStore.chainDesign.dots.firstIndex(where: { $0.id == uuid }) {
                                    
                                    let dotToMove = editorStore.chainDesign.dots[existingIndex]
                                    var targetIndex = index
                                    
                                    if existingIndex < targetIndex {
                                        targetIndex -= 1
                                    }
                                    
                                    if existingIndex != targetIndex {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            editorStore.chainDesign.dots.remove(at: existingIndex)
                                            editorStore.chainDesign.dots.insert(dotToMove, at: targetIndex)
                                            draggedBeadID = nil
                                        }
                                        Haptics.tap()
                                    } else {
                                        draggedBeadID = nil
                                    }
                                } else {
                                    draggedBeadID = nil
                                }
                            } else {
                                draggedBeadID = nil
                            }
                        } else {
                            draggedBeadID = nil
                            if let bead = editorStore.beads.first(where: { $0.name == payload }) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    editorStore.insert(bead: bead, at: index)
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                    insertIndex = index + editorStore.insertCount
                                }
                            }
                        }
                    },
                    onDropExit: {
                        insertIndex = nil
                        isDragging = false
                    }
                )

                if validInsertIndex == index {
                    insertionGap
                }
                Button {
                    if editorStore.isDeleteMode {
                        editorStore.remove(dot: dot)
                        Haptics.tap()
                    } else {
                        if insertIndex == index {
                            insertIndex = nil
                        } else {
                            insertIndex = index
                        }
                    }
                } label: {
                    RemoteImageView(fileName: dot.bead.image, storageFolder: "beads")
                        .frame(width: width, height: height)
                        .opacity(draggedBeadID == dot.id ? 0.2 : 1.0)
                }
                .buttonStyle(.plain)
                .onTapGesture(count: 2) {
                    // Double-tap to delete
                    editorStore.remove(dot: dot)
                    Haptics.tap()
                }
                .onDrag {
                    insertIndex = nil
                    DispatchQueue.main.async { draggedBeadID = dot.id }
                    let provider = NSItemProvider(object: "move:\(dot.id.uuidString):\(dot.bead.name)" as NSString)
                    provider.onDragEnd(for: dot.id)
                    return provider
                }
                .id(dot.id)
            }
            // Letzter Slot (nach letzter Perle)
            if let lastDot = editorStore.chainDesign.dots.last {
                ChainDropSlotView(
                    slotWidth: effectiveBaseSize * lastDot.bead.sizeX,
                    chainHeight: chainHeight,
                    dropZoneExtensionBelow: dropZoneExtensionBelow,
                    showGap: validInsertIndex == editorStore.chainDesign.dots.count,
                    gapWidth: effectiveGapWidth,
                    baseSize: effectiveBaseSize,
                    draggedBeadID: draggedBeadID,
                    onIndexChanged: {
                        isDragging = true
                        insertIndex = editorStore.chainDesign.dots.count
                    },
                    onDrop: { payload in
                        isDragging = false
                        insertIndex = nil
                        
                        let targetIdx = editorStore.chainDesign.dots.count
                        
                        if payload.hasPrefix("move:") {
                            let parts = payload.split(separator: ":")
                            if parts.count == 3 {
                                let uuidStr = String(parts[1])
                                if let uuid = UUID(uuidString: uuidStr),
                                   let existingIndex = editorStore.chainDesign.dots.firstIndex(where: { $0.id == uuid }) {
                                    
                                    let dotToMove = editorStore.chainDesign.dots[existingIndex]
                                    var targetIndex = targetIdx
                                    
                                    if existingIndex < targetIndex {
                                        targetIndex -= 1
                                    }
                                    
                                    if existingIndex != targetIndex {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            editorStore.chainDesign.dots.remove(at: existingIndex)
                                            editorStore.chainDesign.dots.insert(dotToMove, at: targetIndex)
                                            draggedBeadID = nil
                                        }
                                        Haptics.tap()
                                    } else {
                                        draggedBeadID = nil
                                    }
                                } else {
                                    draggedBeadID = nil
                                }
                            } else {
                                draggedBeadID = nil
                            }
                        } else {
                            draggedBeadID = nil
                            if let bead = editorStore.beads.first(where: { $0.name == payload }) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    editorStore.insert(bead: bead, at: targetIdx)
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                    insertIndex = targetIdx
                                }
                            }
                        }
                    },
                    onDropExit: {
                        insertIndex = nil
                        isDragging = false
                    }
                )
            }
            if validInsertIndex == editorStore.chainDesign.dots.count {
                insertionGap
            }
        }
        .padding(.horizontal, 16 * editorStore.zoomScale * gestureScale)
        .frame(minWidth: screenWidth, alignment: .center)
        .background(
            Color.white.opacity(0.001)
                .onTapGesture {
                    insertIndex = nil
                }
        )
        .animation(.easeInOut(duration: 0.15), value: validInsertIndex)
        .onReceive(NotificationCenter.default.publisher(for: .dragDidEnd)) { notification in
            if let userInfo = notification.userInfo, let id = userInfo["id"] as? UUID {
                if draggedBeadID == id {
                    draggedBeadID = nil
                }
            }
        }
    }
    
    private var insertionGap: some View {
        Color.clear
            .frame(width: effectiveGapWidth, height: effectiveBaseSize)
    }
}

// MARK: - Drop-Slot: 0 Breite im Layout, Hit-Bereich = Perlenbreite, reicht nach unten

private struct ChainDropSlotView: View {
    /// Breite des Hit-Bereichs (= Perlenbreite)
    let slotWidth: CGFloat
    let chainHeight: CGFloat
    let dropZoneExtensionBelow: CGFloat
    let showGap: Bool
    let gapWidth: CGFloat
    let baseSize: CGFloat
    let draggedBeadID: UUID?
    let onIndexChanged: () -> Void
    let onDrop: (String) -> Void
    let onDropExit: () -> Void

    private var fullHeight: CGFloat { chainHeight + dropZoneExtensionBelow }

    var body: some View {
        Color.clear
            .frame(width: 0, height: fullHeight)
            .overlay(alignment: .leading) {
                ZStack(alignment: .top) {
                    if showGap {
                        Color.clear
                            .frame(width: gapWidth, height: baseSize)
                    }
                    Color.clear
                        .frame(width: slotWidth, height: fullHeight)
                        .contentShape(Rectangle())
                        .onDrop(of: [UTType.text], delegate: SlotDropDelegate(
                            draggedBeadID: draggedBeadID,
                            onIndexChanged: onIndexChanged,
                            onDrop: onDrop,
                            onDropExit: onDropExit
                        ))
                }
                .frame(width: slotWidth, height: fullHeight)
            }
    }
}

// MARK: - Drop Delegate pro Slot

private struct SlotDropDelegate: DropDelegate {
    let draggedBeadID: UUID?
    let onIndexChanged: () -> Void
    let onDrop: (String) -> Void
    let onDropExit: () -> Void

    func dropEntered(info: DropInfo) {
        onIndexChanged()
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        onIndexChanged()
        return DropProposal(operation: .copy)
    }

    func dropExited(info: DropInfo) {
        onDropExit()
    }

    func performDrop(info: DropInfo) -> Bool {
        if let id = draggedBeadID {
            let movePayload = "move:\(id.uuidString):local"
            onDrop(movePayload)
            return true
        }

        guard let provider = info.itemProviders(for: [UTType.text]).first else {
            return false
        }
        _ = provider.loadObject(ofClass: NSString.self) { object, _ in
            if let name = object as? String {
                DispatchQueue.main.async {
                    onDrop(name)
                }
            }
        }
        return true
    }
}

private struct ContentSizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

// MARK: - Safe Drag End Detection
extension Notification.Name {
    static let dragDidEnd = Notification.Name("dragDidEnd")
}

private class DragStateObserver: NSObject {
    let id: UUID
    init(id: UUID) {
        self.id = id
    }
    deinit {
        let capturedId = self.id
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .dragDidEnd, object: nil, userInfo: ["id": capturedId])
        }
    }
}

private var dragStateObserverKey: UInt8 = 0

extension NSItemProvider {
    func onDragEnd(for id: UUID) {
        let observer = DragStateObserver(id: id)
        objc_setAssociatedObject(self, &dragStateObserverKey, observer, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
