//
//  TimeZoneSection.swift
//  BelloHub
//

import SwiftUI

/// The business time zone (SET-12): shown, and changed with a native menu, the region's zones first
/// (`LanguageRegionRules.timeZoneOptions`). Saved with the rest of Language and region.
struct TimeZoneSection: View {
    let options: [String]
    @Binding var selection: String

    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(
            title: "languageRegion.section.timeZone", subtitle: "languageRegion.section.timeZone.subtitle"
        ) {
            ListCard(dividerInset: Spacing.md) {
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
    }
}
