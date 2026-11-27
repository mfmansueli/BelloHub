//
//  View+ButtonShape.swift
//  BelloHub
//

import SwiftUI

private struct ButtonShapeOutlineModifier: ViewModifier {
    @Environment(\.showsButtonShapes) private var showsButtonShapes

    func body(content: Content) -> some View {
        content.overlay {
            if showsButtonShapes {
                // fieldBorder is the measured 3:1 boundary color (PaletteContrastTests), so the outline is perceivable.
                Capsule().strokeBorder(Palette.fieldBorder, lineWidth: 1).accessibilityHidden(true)
            }
        }
    }
}

extension View {
    /// A capsule outline around a plain text link (a `.buttonStyle(.plain)` row action, a "See all") while Show
    /// Borders (iOS 26's name for Button Shapes) is on, so it reads as a button and not as text. `BelloButtonStyle`
    /// does the same for its own variants; system button styles draw their own shapes.
    func buttonShapeOutline() -> some View {
        modifier(ButtonShapeOutlineModifier())
    }
}
