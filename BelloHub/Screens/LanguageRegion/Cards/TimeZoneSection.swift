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
            value: TimeZoneLabel.text(selection, locale: locale),
            identifier: "languageRegion.timeZoneMenu"
        ) {
            ChoiceListView(
                title: LocalizedStringResource("languageRegion.timeZone"),
                options: options.map { ChoiceOption(id: $0, title: TimeZoneLabel.text($0, locale: locale)) },
                selection: .single(Binding(
                    get: { selection },
                    set: { identifier in if let identifier { selection = identifier } }
                )),
                idPrefix: "languageRegion.timeZone"
            )
        }
    }

    private var menu: some View {
        HStack(spacing: Spacing.row) {
            Text("languageRegion.timeZone").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Picker(selection: $selection) {
                ForEach(options, id: \.self) { identifier in
                    Text(verbatim: TimeZoneLabel.text(identifier, locale: locale)).tag(identifier)
                }
            } label: {
                Text("languageRegion.timeZone")
            }
            .pickerStyle(.menu)
            .tint(Palette.roseText)
            .accessibilityIdentifier("languageRegion.timeZoneMenu")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
    }
}
