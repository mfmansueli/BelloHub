//
//  BelloButtonStyle+Chip.swift
//  BelloHub
//

import SwiftUI

extension BelloButtonStyle {
    /// How a chip draws beside its selection state.
    enum ChipLook: Equatable {
        /// The filter chip.
        case plain
        /// Something she keeps with one tap ("Always remember"): a chosen one shows a check before its word, always.
        case checked
        /// "+ New option": a dashed outline and the accent ink, no fill, so it reads as an action at the end of the
        /// options rather than one more option.
        case add
    }

    /// A filter chip: a choice, not an action, so it keeps its own capsule look beside the glass levels (BTN-1).
    /// 44 pt high; under `.controlSize(.small)` a 36 pt capsule that still answers in 44 pt, for options inside a card;
    /// under `.controlSize(.large)` it answers in the 56 pt glove size around the same 44 pt capsule, so
    /// the rows of a long list of answers stay as close as drawn. Pressing scales to 0.97 with the selection
    /// haptic; both respect Reduce Motion.
    struct ChipStyle: ButtonStyle {
        let selected: Bool
        var look = ChipLook.plain
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.motionPolicy) private var policy
        @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor
        @Environment(\.controlSize) private var controlSize

        func makeBody(configuration: Configuration) -> some View {
            let isPressed = configuration.isPressed
            return OneLineFit { label(configuration) }
                .font(Typography.metaStrong)
                .foregroundStyle(ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, isSmall ? Spacing.row : Spacing.md)
                // Wide as well as tall: a one-syllable answer ("रखें") was a 51 pt target in the glove-size flow.
                .frame(minWidth: target, minHeight: isSmall ? Self.smallHeight : Spacing.touchTarget)
                .background(fill, in: Capsule())
                .overlay { border }
                .frame(minHeight: target)
                .contentShape(Rectangle())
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
            if selected, differentiatesWithoutColor || look == .checked {
                HStack(spacing: Spacing.xs) {
                    Image(icon: .check).accessibilityHidden(true)
                    configuration.label
                }
            } else {
                configuration.label
            }
        }

        static let smallHeight: CGFloat = 36

        private var isSmall: Bool { controlSize <= .small }

        private var target: CGFloat {
            controlSize >= .large ? Spacing.gloveTarget : Spacing.touchTarget
        }

        private var ink: Color {
            if look == .add { return Palette.roseText }
            return selected ? Palette.selectionInk : Palette.ink
        }

        private var fill: Color {
            if look == .add { return .clear }
            return selected ? Palette.selectionFill : Palette.surface
        }

        @ViewBuilder
        private var border: some View {
            if look == .add {
                // Why the field border's color: it is measured at 3:1 on the page (WCAG 1.4.11), dashed or not.
                Capsule().strokeBorder(Palette.fieldBorder, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            } else if selected {
                // Why a ring: the selection fill is only 1.4:1 against the page in light, so the 1.5 pt ring in the
                // label color is what makes the selected state perceivable (WCAG 1.4.11).
                Capsule().strokeBorder(Palette.selectionInk, lineWidth: 1.5)
            } else {
                Capsule().strokeBorder(Palette.fieldBorder, lineWidth: 1)
            }
        }
    }
}
