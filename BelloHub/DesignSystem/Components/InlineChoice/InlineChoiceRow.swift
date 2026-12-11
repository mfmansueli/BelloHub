//
//  InlineChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// One option of a checked list (More canvas R6, D274), the in-place form of the rows `ChoiceListView` pushes: an
/// optional icon tile in its area's color, the option's words, an optional line under them when the option needs one,
/// and a check at the end while chosen. It replaces the option cards (`ChoiceCard`) in settings and in onboarding.
/// Several rows sit in one `ListCard` (`InlineChoiceList` builds it from a list of options). A control drawn over
/// the row's end (the setup's pencil) keeps its place with `reservesTrailing`. At the accessibility text sizes the
/// icon and the check go on a line of their own above the words, so the words keep the row's whole width, and a word
/// wider than that (`words`) keeps whole at the largest size that fits, as `ChoiceCard` did. Reads as one element
/// ("Haircut, 60 min, selected"); the change gives the selection haptic.
struct InlineChoiceRow: View {
    let title: Text
    var subtitle: Text?
    var icon: Icon?
    var area: IconTile.Area = .rest
    let isSelected: Bool
    /// Keeps the place of a control drawn over the row's end, so the words never run under it.
    var reservesTrailing = false
    /// The title's words, measured so none is ever cut; empty when the title is short and fixed.
    var words: [String] = []
    let identifier: String
    let action: () -> Void

    @Environment(\.motionPolicy) private var policy
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight

    var body: some View {
        Button(action: action) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        HStack(spacing: Spacing.row) {
                            if let icon { IconTile(icon: icon, area: area) }
                            Spacer(minLength: 0)
                            check
                        }
                        .padding(.trailing, reservesTrailing ? Spacing.touchTarget : 0)
                        texts
                    }
                    .padding(.trailing, Spacing.md)
                } else {
                    HStack(spacing: Spacing.row) {
                        if let icon { IconTile(icon: icon, area: area) }
                        texts
                        check
                    }
                    .padding(.trailing, reservesTrailing ? Spacing.md + Spacing.touchTarget : Spacing.md)
                }
            }
            .padding(.leading, Spacing.md)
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

    private var texts: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            titleText
            if let subtitle {
                subtitle
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// A word wider than the row keeps whole at the largest size that fits, as `DateFieldRow` does.
    @ViewBuilder
    private var titleText: some View {
        if words.isEmpty {
            styledTitle.fixedSize(horizontal: false, vertical: true)
        } else {
            ViewThatFits(in: .horizontal) {
                ForEach(dynamicTypeSize.stepsDown, id: \.self) { size in
                    styledTitle
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...size)
                        .frame(idealWidth: Typography.bodyStrong.widestWord(
                            of: words, at: size, legibilityWeight: legibilityWeight
                        ), alignment: .leading)
                }
            }
        }
    }

    private var styledTitle: some View {
        title
            .font(Typography.bodyStrong)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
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
