//
//  WeekClockCard.swift
//  BelloHub
//

import SwiftUI

/// The week start and the clock of Language and region (7.2), two segmented choices in one card; each becomes the
/// card's menu row when its words do not fit whole (a weekday such as "segunda-feira", SEG-1). The region sets a
/// default for both; the card shows the effective value and the bindings record her override.
struct WeekClockCard: View {
    @Binding var firstWeekday: Int
    @Binding var use24Hour: Bool

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            SegmentedChoiceRow(
                title: "languageRegion.weekStart", selection: $firstWeekday,
                options: LanguageRegionRules.weekStartOptions,
                label: { LocalePreview.weekdayName($0, locale: locale) },
                identifier: "languageRegion.weekStartPicker", titleStyle: .rowTitle, placement: .listRow
            )
            SegmentedChoiceRow(
                title: "languageRegion.clock", selection: $use24Hour, options: [true, false],
                label: { clockTitle(use24Hour: $0) },
                identifier: "languageRegion.clockPicker", titleStyle: .rowTitle, placement: .listRow
            )
        }
    }

    private func clockTitle(use24Hour: Bool) -> String {
        let key: LocalizedStringResource = use24Hour ? "languageRegion.clock.24" : "languageRegion.clock.12"
        return key.resolved(in: locale)
    }
}
