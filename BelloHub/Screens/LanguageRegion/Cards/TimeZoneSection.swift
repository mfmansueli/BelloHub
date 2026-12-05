//
//  TimeZoneSection.swift
//  BelloHub
//

import SwiftUI

/// The business time zone (SET-12), the region's zones first (`LanguageRegionRules.timeZoneOptions`). A few zones
/// stay the native menu; more (the United States, Brazil, Mexico, Indonesia) become a row that pushes the list
/// (D108). Saved with the rest of Language and region.
struct TimeZoneSection: View {
    let options: [String]
    @Binding var selection: String

    @Environment(\.locale) private var locale

    /// D108: up to five short options read at a glance in a menu; more need their own screen.
    private static let menuLimit = 5

    var body: some View {
        SettingsSection(
            title: "languageRegion.section.timeZone", subtitle: "languageRegion.section.timeZone.subtitle"
        ) {
            ListCard(dividerInset: Spacing.md) {
                if options.count > Self.menuLimit { link } else { menu }
            }
        }
    }

    // MARK: - Parts

    private var link: some View {
        ChoiceLink(
            title: LocalizedStringResource("languageRegion.timeZone"),
            value: label(selection),
            identifier: "languageRegion.timeZoneMenu"
        ) {
            ChoiceListView(
                title: LocalizedStringResource("languageRegion.timeZone"),
                options: options.map {
                    ChoiceOption(id: $0, title: label($0), identifier: $0)
                },
                selection: .single(Binding(
                    get: { selection },
                    set: { identifier in if let identifier { selection = identifier } }
                )),
                idPrefix: "languageRegion.timeZone"
            )
        }
    }

    /// The shared menu row, not the system picker's capsule beside a label: the capsule wrapped "Central European
    /// Time" into a narrow column and cut the label off (owner, 2026-11-28); the row grows with its words instead.
    private var menu: some View {
        MenuRow(
            title: "languageRegion.timeZone", selection: $selection,
            value: label(selection)
        ) {
            ForEach(options, id: \.self) { identifier in
                Text(spoken: label(identifier), locale: locale).tag(identifier)
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier("languageRegion.timeZoneMenu")
    }

    /// The zone in her language, with its city only when another zone on offer has the same name (SEG-1).
    private func label(_ identifier: String) -> String {
        TimeZoneLabel.text(identifier, among: options, locale: locale)
    }
}
