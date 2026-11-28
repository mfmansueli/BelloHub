//
//  HomeCountRow.swift
//  BelloHub
//

import SwiftUI

/// A row of Home's "Today" card and of its secondary cards: a tinted icon tile, a title, an optional line under it, a
/// count and a chevron. The label of a `Button` or `NavigationLink`; VoiceOver reads it as one element ("Reminders
/// ready to send, 3"). The count stands apart from the sentence so no plural has to be built.
struct HomeCountRow: View {
    enum Tone {
        case rose
        case sage
        case peach

        var foreground: Color {
            switch self {
            case .rose: Palette.roseDeepText
            case .sage: Palette.sageText
            case .peach: Palette.peachText
            }
        }

        var background: Color {
            switch self {
            case .rose: Palette.roseWash
            case .sage: Palette.sageWash
            case .peach: Palette.peachWash
            }
        }
    }

    let icon: Icon
    var tone = Tone.rose
    let title: Text
    var subtitle: Text?
    var count: String?

    /// The shared row (ROW-1): the count and the chevron at the end. The chevron no longer sets
    /// `flipsForRightToLeftLayoutDirection`: `chevron.forward` already points the reading way, and flipping it again
    /// pointed it backwards in Arabic.
    var body: some View {
        ListRowContent(title: title, accessories: (count.map { [.count($0)] } ?? []) + [.chevron]) {
            Image(icon: icon)
                .foregroundStyle(tone.foreground)
                .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                .background(tone.background, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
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

#Preview {
    ListCard(dividerInset: 72) {
        HomeCountRow(icon: .chat, title: Text(verbatim: "Reminders ready to send"), count: "3")
        HomeCountRow(icon: .calendar, tone: .sage, title: Text(verbatim: "Week at a glance"),
                     subtitle: Text(verbatim: "open slots"), count: "12")
    }
    .padding()
}
