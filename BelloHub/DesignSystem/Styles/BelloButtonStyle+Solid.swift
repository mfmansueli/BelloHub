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
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.controlSize) private var controlSize

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .padding(.horizontal, Spacing.lg)
                .padding(.vertical, Spacing.row)
                .frame(minHeight: controlSize >= .extraLarge ? Spacing.gloveTarget : Spacing.touchTarget + Spacing.sm)
                .background(fill, in: Capsule())
                .overlay {
                    if let border { Capsule().strokeBorder(border, lineWidth: 1) }
                }
                .contentShape(Capsule())
                .opacity(configuration.isPressed ? 0.85 : 1)
                .opacity(isEnabled ? 1 : 0.4)
        }
    }
}
