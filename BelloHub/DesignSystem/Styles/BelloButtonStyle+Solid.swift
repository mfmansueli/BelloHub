//
//  BelloButtonStyle+Solid.swift
//  BelloHub
//

import SwiftUI

extension BelloButtonStyle {
    /// What a glass level becomes with Reduce Transparency on: the same capsule as an opaque fill, so nothing behind it
    /// shows through and every label sits on a color the contrast tests measure. Pressing dims the fill a little.
    struct SolidStyle: ButtonStyle {
        let fill: Color
        let border: Color?
        /// A tile (`Variant.isTile`): a rounded rectangle at every size, with the side inset of the larger sizes.
        var isTile = false
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.controlSize) private var controlSize
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .padding(.horizontal, isLarge || isTile ? Spacing.row : Spacing.lg)
                .padding(.vertical, Spacing.row)
                .frame(minHeight: controlSize >= .extraLarge ? Spacing.gloveTarget : BelloButtonStyle.standardHeight)
                .background(fill, in: shape)
                .overlay {
                    if let border { shape.strokeBorder(border, lineWidth: 1) }
                }
                .contentShape(shape)
                .opacity(configuration.isPressed ? 0.85 : 1)
                .opacity(isEnabled ? 1 : 0.4)
        }

        private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

        /// The glass levels' shape (`StyledButton.borderShape`): a rounded rectangle at the accessibility sizes, so a
        /// wrapped label keeps the width.
        private var shape: ButtonBorderShape {
            if isTile { return .roundedRectangle(radius: Radius.tile) }
            return isLarge ? .roundedRectangle(radius: Radius.card) : .capsule
        }
    }
}
