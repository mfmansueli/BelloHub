//
//  BelloButtonStyle+Chip.swift
//  BelloHub
//

import SwiftUI

extension BelloButtonStyle {
    /// A filter chip: a choice, not an action, so it keeps its own capsule look beside the glass levels (BTN-1).
    /// 44 pt high, 56 pt (the glove size) under `.controlSize(.large)`. Pressing scales to 0.97 with the selection
    /// haptic; both respect Reduce Motion.
    struct ChipStyle: ButtonStyle {
        let selected: Bool
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.motionPolicy) private var policy
        @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor
        @Environment(\.controlSize) private var controlSize

        func makeBody(configuration: Configuration) -> some View {
            let isPressed = configuration.isPressed
            return OneLineFit { label(configuration) }
                .font(Typography.metaStrong)
                .foregroundStyle(selected ? Palette.selectionInk : Palette.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.md)
                .frame(minHeight: controlSize >= .large ? Spacing.gloveTarget : Spacing.touchTarget)
                .background(selected ? Palette.selectionFill : Palette.surface, in: Capsule())
                .overlay { border }
                .contentShape(Capsule())
                .scaleEffect(isPressed && policy.allowsMovement ? Motion.pressScale : 1)
                .opacity(isPressed && policy.allowsFade ? 0.97 : 1)
                .animation(policy.allowsMovement ? Motion.ease(Motion.Duration.press) : nil, value: isPressed)
                .opacity(isEnabled ? 1 : 0.4)
                .sensoryFeedback(.selection, trigger: isPressed) { _, pressed in pressed }
        }

        /// Differentiate Without Color puts a check before the label of a selected chip, whose state otherwise rides
        /// on its fill and ring color.
        @ViewBuilder
        private func label(_ configuration: Configuration) -> some View {
            if selected, differentiatesWithoutColor {
                HStack(spacing: Spacing.xs) {
                    Image(icon: .check).accessibilityHidden(true)
                    configuration.label
                }
            } else {
                configuration.label
            }
        }

        @ViewBuilder
        private var border: some View {
            if selected {
                // Why a ring: the selection fill is only 1.4:1 against the page in light, so the 1.5 pt ring in the
                // label color is what makes the selected state perceivable (WCAG 1.4.11).
                Capsule().strokeBorder(Palette.selectionInk, lineWidth: 1.5)
            } else {
                Capsule().strokeBorder(Palette.fieldBorder, lineWidth: 1)
            }
        }
    }
}
