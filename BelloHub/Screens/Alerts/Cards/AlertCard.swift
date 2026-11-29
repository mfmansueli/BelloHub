//
//  AlertCard.swift
//  BelloHub
//

import SwiftUI

/// One alert of the Alerts tab: a tinted icon, a title, a sentence and one action. The whole card is read as one
/// element for VoiceOver, with its action reachable inside it.
struct AlertCard<Action: View>: View {
    enum Tone {
        case sage
        case rose
        case peach

        fileprivate var wash: Color {
            switch self {
            case .sage: Palette.sageWash
            case .rose: Palette.roseWash
            case .peach: Palette.peachWash
            }
        }

        fileprivate var accent: Color {
            switch self {
            case .sage: Palette.sageText
            case .rose: Palette.roseDeepText
            case .peach: Palette.peachText
            }
        }
    }

    let icon: Icon
    let tone: Tone
    let title: Text
    let message: Text
    /// On the combined text element, never on the card: the action inside keeps its own identifier.
    let identifier: String
    @ViewBuilder var action: Action

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            header {
                Image(icon: icon)
                    .iconFont(16, weight: .medium)
                    .foregroundStyle(tone.accent)
                    .iconFrame(36)
                    .background(tone.wash, in: Circle())
                    .accessibilityHidden(true)
                // Grows to fit every line: a long name and a long weekday (pt-BR, de) take three lines.
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    title.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    message.font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)
            // A stop of the "Waiting for you" rotor when the screen lists it there (`AlertsRotorEntries`).
            .rotorStop(identifier)
            action
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
    }

    /// The icon beside the words; at the accessibility text sizes above them, so the words keep the card's width:
    /// beside them the 36 pt circle left German "Buchungsanfrage" a column too narrow, and it broke inside the word
    /// (SNAP-1's snapshots).
    private var header: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.row))
    }
}
