//
//  ImportSourceRow.swift
//  BelloHub
//

import SwiftUI

/// One way to bring clients in: an icon tile, a title and a line under it, the whole row one button. Only sources
/// that work have a row (D83: "Other booking apps, Coming soon" was removed before App Review).
struct ImportSourceRow: View {
    enum Tone {
        case sand
        case sage
        case peach

        fileprivate var fill: Color {
            switch self {
            case .sand: Palette.neutralWash
            case .sage: Palette.sageWash
            case .peach: Palette.peachWash
            }
        }

        fileprivate var symbol: Color {
            switch self {
            case .sand: Palette.neutralText
            case .sage: Palette.sageText
            case .peach: Palette.peachText
            }
        }
    }

    let icon: Icon
    let tone: Tone
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { content }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier(identifier)
    }

    private var content: some View {
        HStack(spacing: Spacing.row) {
            Image(icon: icon)
                .iconFont(20, weight: .medium)
                .foregroundStyle(tone.symbol)
                .iconFrame(44)
                .background(tone.fill, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(subtitle).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: Spacing.sm)
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(Palette.ink3)
                .flipsForRightToLeftLayoutDirection(true)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
