//
//  BeforeVisitPart.swift
//  BelloHub
//

import SwiftUI

/// One part of the summary: its icon, its title and its lines. With an action the whole part is one button.
struct BeforeVisitPart<Lines: View>: View {
    let icon: Icon
    var tint: Color = Palette.peachText
    var ink: Color = Palette.ink
    let title: Text
    let identifier: String
    var action: (() -> Void)?
    var showsChevron = false
    @ViewBuilder let lines: Lines
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Where the words start, for the line between two parts.
    static var textInset: CGFloat { Spacing.md + iconWidth + Spacing.row }
    private static var iconWidth: CGFloat { 22 }

    var body: some View {
        Group {
            if let action {
                Button(action: action) { content }.buttonStyle(.belloRow)
            } else {
                content
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private var content: some View {
        // At the accessibility sizes the icon goes above the words, so no long word is split beside it (an SE).
        let stacks = typeSize.isAccessibilitySize
        let layout = stacks
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.row))
        return layout {
            HStack(spacing: Spacing.row) {
                Image(icon: icon)
                    .iconFont(17, weight: .semibold)
                    .foregroundStyle(tint)
                    .iconFrame(width: Self.iconWidth)
                if stacks {
                    Spacer(minLength: 0)
                    chevron
                }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title.font(Typography.calloutStrong)
                lines
            }
            .font(Typography.meta)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !stacks { chevron }
        }
        .foregroundStyle(ink)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var chevron: some View {
        if showsChevron, action != nil {
            Image(icon: .forward)
                .iconFont(13, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .frame(maxHeight: typeSize.isAccessibilitySize ? nil : .infinity)
                .accessibilityHidden(true)
        }
    }
}
