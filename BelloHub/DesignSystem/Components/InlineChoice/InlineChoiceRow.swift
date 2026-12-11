//
//  InlineChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// One option of a checked list (More canvas R6, D274), the in-place form of the rows `ChoiceListView` pushes: an
/// optional icon tile in its area's color, the option's words, an optional line under them when the option needs one,
/// and a check at the end while chosen. It replaces the option cards (`ChoiceCard`) in settings and in onboarding.
/// Several rows sit in one `ListCard` (`InlineChoiceList` builds it from a list of options). A control drawn over
/// the row's end (the setup's pencil) keeps its place with `reservesTrailing`. Reads as one element ("Haircut, 60
/// min, selected"); the change gives the selection haptic.
struct InlineChoiceRow: View {
    let title: Text
    var subtitle: Text?
    var icon: Icon?
    var area: IconTile.Area = .rest
    let isSelected: Bool
    /// Keeps the place of a control drawn over the row's end, so the words never run under it.
    var reservesTrailing = false
    let identifier: String
    let action: () -> Void

    @Environment(\.motionPolicy) private var policy
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.row) {
                if let icon { IconTile(icon: icon, area: area) }
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    title
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let subtitle {
                        subtitle
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                check
            }
            .padding(.leading, Spacing.md)
            .padding(.trailing, reservesTrailing ? Spacing.md + Spacing.touchTarget : Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }

    /// The check keeps its place while off, so choosing never moves the words under her finger.
    private var check: some View {
        Image(icon: .check)
            .iconFont(17, weight: .semibold)
            .foregroundStyle(Palette.roseText)
            .opacity(isSelected ? 1 : 0)
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: isSelected)
            .accessibilityHidden(true)
    }
}
