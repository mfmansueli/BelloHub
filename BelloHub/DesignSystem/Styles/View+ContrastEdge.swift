//
//  View+ContrastEdge.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// The 1 pt `Palette.roundEdge` line around a round surface (the dock, the round actions, a notice, the cover
    /// chips), drawn only with Increase Contrast (D196, owner 2026-12-06): without it the line was decoration the
    /// surface's own color already gives, and with it the edge helps tell the surface from what is behind.
    func contrastEdge(_ shape: some InsettableShape, isActive: Bool = true) -> some View {
        modifier(ContrastEdgeModifier(shape: shape, isActive: isActive))
    }
}

private struct ContrastEdgeModifier<EdgeShape: InsettableShape>: ViewModifier {
    let shape: EdgeShape
    let isActive: Bool
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content.overlay {
            if isActive, contrast == .increased { shape.strokeBorder(Palette.roundEdge, lineWidth: 1) }
        }
    }
}
