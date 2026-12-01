//
//  View+FieldBorder.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// The border of every input (owner, 2026-11-28): the field's own border turns orange (`roseText`, 2 pt) while it
    /// has focus, instead of a second ring drawn around it; coral when it holds an error, focused or not. One owner, so
    /// text fields, notes, the sign-in fields and menus that look like fields all behave the same. Measured in
    /// `PaletteContrastTests`: both colors keep 3:1 against the page and the field fill (WCAG 1.4.11).
    func fieldBorder<S: InsettableShape>(focused: Bool, error: Bool = false, in shape: S) -> some View {
        modifier(FieldBorderModifier(shape: shape, isFocused: focused, hasError: error))
    }

    /// The same, in the standard input shape (`Radius.input`).
    func fieldBorder(focused: Bool, error: Bool = false) -> some View {
        fieldBorder(
            focused: focused, error: error, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
        )
    }
}

private struct FieldBorderModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    let isFocused: Bool
    let hasError: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var color: Color {
        if hasError { return Palette.coralText }
        return isFocused ? Palette.roseText : Palette.fieldBorder
    }

    // The animation sits on the border alone. On the whole field it also animated the text field's own layout as it
    // took focus, and the first tap then read as a double tap: the word under the finger was selected and the
    // suggestions bar opened (owner, 2026-11-28).
    func body(content: Content) -> some View {
        content
            .overlay {
                shape.strokeBorder(color, lineWidth: isFocused ? 2 : 1.5)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: isFocused)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: hasError)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}
