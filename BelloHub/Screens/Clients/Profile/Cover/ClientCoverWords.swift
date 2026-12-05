//
//  ClientCoverWords.swift
//  BelloHub
//

import SwiftUI

/// The words of a client's cover: her name, the one line that matters now, the day her return is due, her labels.
/// White over a photo (`CoverPalette` keeps them readable), ink on the mist.
struct ClientCoverWords: View {
    let client: Client
    let line: ClientCoverLine
    let suggestedReturn: Date?
    let chips: [ClientProfileChip]
    let formatters: Formatters
    let now: Date
    let onPhoto: Bool
    let onEdit: () -> Void
    let onOpenLast: (BeforeVisitSummary.LastTime) -> Void
    @Environment(\.locale) private var locale

    private var ink: Color { onPhoto ? PhotoOverlayPalette.ink : Palette.ink }

    var body: some View {
        VStack(spacing: Spacing.xs) {
            Text(verbatim: client.name)
                .font(Typography.screenTitle)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("clientProfile.name")
                .allowsHitTesting(false)
            lineView
            if let suggestedReturn {
                Text(LocalizedStringResource(
                    "clientRecord.next.suggestedReturn",
                    defaultValue: "Suggested return by \(formatters.shortDate(suggestedReturn))"
                ).localized(in: locale))
                .font(Typography.meta)
                .accessibilityIdentifier("clientRecord.next.suggestedReturn")
                .allowsHitTesting(false)
            }
            if !chips.isEmpty {
                ClientCoverChips(chips: chips, clientID: client.id, onPhoto: onPhoto, onEdit: onEdit)
                    .padding(.top, Spacing.xs)
            }
        }
        .foregroundStyle(ink)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Spacing.gutter)
        .accessibilityElement(children: .contain)
        // Read before the photo behind it.
        .accessibilitySortPriority(1)
    }

    /// The last time opens that visit, or the form when nothing is written.
    @ViewBuilder
    private var lineView: some View {
        if case .last(let last) = line {
            Button { onOpenLast(last) } label: {
                HStack(spacing: Spacing.xs) {
                    lineText
                    Image(icon: .forward).iconFont(10, weight: .semibold).accessibilityHidden(true)
                }
                .frame(minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("clientProfile.line")
        } else {
            lineText
                .accessibilityIdentifier("clientProfile.line")
                .allowsHitTesting(false)
        }
    }

    private var lineText: some View {
        Text(spoken: line.parts(formatters: formatters, locale: locale, now: now).joined(separator: " · "),
             locale: locale)
            .font(Typography.meta)
    }
}

#if DEBUG
#Preview {
    ClientCoverWords(
        client: Client(name: "Ana Costa", createdAt: .now), line: .firstTime, suggestedReturn: nil,
        chips: [.tag("VIP"), .noShows(2)],
        formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "EUR"), now: .now, onPhoto: false,
        onEdit: {}, onOpenLast: { _ in }
    )
    .background(MistBackdrop())
}
#endif
