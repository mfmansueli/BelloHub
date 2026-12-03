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
    @Environment(\.locale) private var locale

    private var ink: Color { onPhoto ? HeroPalette.ink : Palette.ink }

    var body: some View {
        VStack(spacing: Spacing.xs) {
            Text(verbatim: client.name)
                .font(Typography.screenTitle)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("clientProfile.name")
                .allowsHitTesting(false)
            Text(spoken: line.parts(formatters: formatters, locale: locale, now: now).joined(separator: " · "),
                 locale: locale)
                .font(Typography.meta)
                .accessibilityIdentifier("clientProfile.line")
                .allowsHitTesting(false)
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
}

#if DEBUG
#Preview {
    ClientCoverWords(
        client: Client(name: "Ana Costa", createdAt: .now), line: .firstTime, suggestedReturn: nil,
        chips: [.tag("VIP"), .noShows(2)],
        formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "EUR"), now: .now, onPhoto: false
    ) {}
    .background(MistBackdrop())
}
#endif
