//
//  ZoomableContainer.swift
//  BelloHub
//

import SwiftUI

/// A photo fitted to the screen that can be pinched to zoom (1x to 4x) and dragged while zoomed; a double tap goes to
/// 2x and back. With Reduce Motion the zoom jumps instead of animating. Leaving it resets it. The record's photo viewer
/// and the full-screen avatar photo both zoom through here, so the two never feel different.
struct ZoomableContainer<Content: View>: View {
    let label: Text
    let identifier: String
    @ViewBuilder let content: () -> Content

    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        content()
            .scaleEffect(scale)
            .offset(offset)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .clipped()
            .gesture(magnify)
            .simultaneousGesture(scale > 1 ? pan : nil)
            .onTapGesture(count: 2) { toggleZoom() }
            .onDisappear { reset() }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isImage)
            .accessibilityAction(named: Text("photoViewer.zoom")) { toggleZoom() }
            .accessibilityIdentifier(identifier)
    }

    private var magnify: some Gesture {
        MagnifyGesture()
            .onChanged { value in scale = PhotoViewerRules.clampedScale(lastScale * value.magnification) }
            .onEnded { _ in
                lastScale = scale
                if scale == 1 { reset() }
            }
    }

    private var pan: some Gesture {
        DragGesture()
            .onChanged { value in
                offset = CGSize(
                    width: lastOffset.width + value.translation.width,
                    height: lastOffset.height + value.translation.height
                )
            }
            .onEnded { _ in lastOffset = offset }
    }

    private func toggleZoom() {
        let next = PhotoViewerRules.toggledScale(scale)
        withAnimation(reduceMotion ? nil : .snappy) {
            scale = next
            lastScale = next
            if next == 1 {
                offset = .zero
                lastOffset = .zero
            }
        }
    }

    private func reset() {
        scale = 1
        lastScale = 1
        offset = .zero
        lastOffset = .zero
    }
}
