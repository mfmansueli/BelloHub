//
//  TimeZoneSection.swift
//  BelloHub
//

import SwiftUI

/// The business time zone (SET-12, D215): the shared `TimeZoneChoiceRow`, her country's zones only
/// (`BusinessTimeZones`). Saved with the rest of Language and region.
struct TimeZoneSection: View {
    let options: [String]
    @Binding var selection: String

    var body: some View {
        SettingsSection(
            title: "languageRegion.section.timeZone", subtitle: "languageRegion.section.timeZone.subtitle"
        ) {
            TimeZoneChoiceRow(
                options: options, selection: $selection,
                identifier: "languageRegion.timeZoneMenu", listPrefix: "languageRegion.timeZone"
            )
        }
    }
}
