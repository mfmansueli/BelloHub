//
//  FloatingDock.swift
//  BelloHub
//

import SwiftUI

/// The bar that floats over a visit's page on its own rounded surface (D163, R5), with the page scrolling behind it:
/// the form, the dictation, its review and the saved page. One shape, so every step ends in the same place. Put it in
/// `safeAreaInset(edge: .bottom)`.
struct FloatingDock<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Palette.surface, in: shape)
            .overlay { shape.strokeBorder(Palette.roundEdge, lineWidth: 1) }
            .environment(\.isOnMist, false)
            .padding(.horizontal, Spacing.row)
            .padding(.vertical, Spacing.sm)
            // It always takes the height its buttons need.
            .fixedSize(horizontal: false, vertical: true)
            .motionBar()
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Radius.dock, style: .continuous) }
}
