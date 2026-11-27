//
//  ChoiceCard.swift
//  BelloHub
//

import SwiftUI

/// A card she taps to switch a choice on or off: a profession, a suggested service. Selected cards are raised with
/// an ink outline and a check; the others sit flat. Reads as one element ("Esthetician, selected").
struct ChoiceCard: View {
    let title: Text
    let subtitle: Text?
    /// Draws the subtitle in the accent color, for a line that says "this one is yours".
    let emphasizesSubtitle: Bool
    let isSelected: Bool
    let identifier: String?
    let action: () -> Void

    init(
        title: String, subtitle: String? = nil, emphasizesSubtitle: Bool = false, isSelected: Bool,
        identifier: String? = nil, action: @escaping () -> Void
    ) {
        self.init(
            title: Text(verbatim: title), subtitle: subtitle.map { Text(verbatim: $0) },
            emphasizesSubtitle: emphasizesSubtitle, isSelected: isSelected, identifier: identifier, action: action
        )
    }

    /// For a title whose spoken form differs from what it shows (a screen's `Text(spoken:locale:)`: a name read
    /// without its bidi isolates).
    init(
        title: Text, subtitle: Text? = nil, emphasizesSubtitle: Bool = false, isSelected: Bool,
        identifier: String? = nil, action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.emphasizesSubtitle = emphasizesSubtitle
        self.isSelected = isSelected
        self.identifier = identifier
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.row) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    title
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                    if let subtitle {
                        subtitle
                            .font(Typography.meta)
                            .foregroundStyle(emphasizesSubtitle ? Palette.roseText : Palette.ink2)
                            .multilineTextAlignment(.leading)
                    }
                }
                Spacer(minLength: Spacing.sm)
                // The check's place is kept when it is off, so selecting a card never changes its width (a
                // `FittingGrid` would otherwise switch columns under her finger).
                Image(icon: .check)
                    .iconFont(13, weight: .bold)
                    .foregroundStyle(Palette.onAction)
                    .iconFrame(28)
                    .background(Palette.action, in: Circle())
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(isSelected ? Palette.surface : Palette.sunken, in: shape)
            .overlay { if isSelected { shape.strokeBorder(Palette.selectionInk, lineWidth: 1.5) } }
            .contentShape(shape)
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier ?? "")
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
    }
}

private struct ChoicePressStyle: ButtonStyle {
    @Environment(\.motionPolicy) private var policy

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && policy.allowsMovement ? Motion.pressScaleRow : 1)
            .animation(policy.allowsMovement ? Motion.ease(Motion.Duration.press) : nil, value: configuration.isPressed)
            .sensoryFeedback(.selection, trigger: configuration.isPressed) { _, pressed in pressed }
    }
}
