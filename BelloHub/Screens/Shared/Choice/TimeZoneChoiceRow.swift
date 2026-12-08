//
//  TimeZoneChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// The business time zone (D215), from the zones of her business country (`BusinessTimeZones`). Language and region
/// and the setup's "Where do you see clients?" step share it, right under the country row. A few zones stay the
/// native menu; more (the United States, Brazil, Mexico, Indonesia) become a row that pushes the list (D108), so it
/// must sit on a `NavigationStack`.
struct TimeZoneChoiceRow: View {
    let options: [String]
    @Binding var selection: String
    /// The row's identifier; the list's rows are `<listPrefix>.<zone>`.
    let identifier: String
    let listPrefix: String

    @Environment(\.locale) private var locale

    /// D108: up to five short options read at a glance in a menu; more need their own screen.
    private static let menuLimit = 5

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            if options.count > Self.menuLimit { link } else { menu }
        }
    }

    // MARK: - Parts

    private var link: some View {
        ChoiceLink(
            title: LocalizedStringResource("languageRegion.timeZone"), value: label(selection), identifier: identifier
        ) {
            ChoiceListView(
                title: LocalizedStringResource("languageRegion.timeZone"),
                options: options.map { ChoiceOption(id: $0, title: label($0), identifier: $0) },
                selection: .single(Binding(
                    get: { selection },
                    set: { zone in if let zone { selection = zone } }
                )),
                idPrefix: listPrefix
            )
        }
    }

    /// The shared menu row, not the system picker's capsule beside a label: the capsule wrapped "Central European
    /// Time" into a narrow column and cut the label off (owner, 2026-11-28); the row grows with its words instead.
    private var menu: some View {
        MenuRow(title: "languageRegion.timeZone", selection: $selection, value: label(selection)) {
            ForEach(options, id: \.self) { zone in
                Text(spoken: label(zone), locale: locale).tag(zone)
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier(identifier)
    }

    /// The zone in her language, with its city only when another zone on offer has the same name (SEG-1).
    private func label(_ zone: String) -> String {
        TimeZoneLabel.text(zone, among: options, locale: locale)
    }
}
