//
//  MoreRow.swift
//  BelloHub
//

import SwiftUI

/// One row of a More section: a tinted icon tile, a title, an optional line under it and, for a row that opens a
/// screen, a chevron. It is the label of a `NavigationLink` or a `Button`; the caller puts the identifier on that.
struct MoreRow: View {
    /// The tile's color pair, always a `Palette` wash with its matching deep text color (3:1 or more for the icon).
    enum Tint {
        case rose
        case sage
        case peach
        case neutral

        fileprivate var foreground: Color {
            switch self {
            case .rose: Palette.roseDeepText
            case .sage: Palette.sageText
            case .peach: Palette.peachText
            case .neutral: Palette.neutralText
            }
        }

        fileprivate var background: Color {
            switch self {
            case .rose: Palette.roseWash
            case .sage: Palette.sageWash
            case .peach: Palette.peachWash
            case .neutral: Palette.neutralWash
            }
        }
    }

    let icon: Icon
    var tint = Tint.rose
    let title: Text
    var subtitle: Text?
    var showsChevron = false

    /// The shared row (ROW-1). The title and the subtitle grow to every line they need: a long subtitle (the form key)
    /// must never be cut.
    var body: some View {
        ListRowContent(title: title, accessories: showsChevron ? [.chevron] : []) {
            Image(icon: icon)
                .foregroundStyle(tint.foreground)
                .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                .background(tint.background, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .accessibilityHidden(true)
        } details: {
            if let subtitle { subtitle }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
