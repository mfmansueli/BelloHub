//
//  RecordPendingSection.swift
//  BelloHub
//

import SwiftUI

/// "Records to finish" in Alerts: every record still owed (`RecordPending`), one row each, three before
/// "See all". A completed booking with nothing written and a draft both open the visit form at once.
/// The same visit is never listed twice, here or between Home and Alerts.
struct RecordPendingSection: View {
    let pending: RecordPending
    let clientNames: [UUID: String]
    let formatters: Formatters
    let now: Date
    let onOpen: (RecordPending.Item) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(title: "alerts.section.records").motionRow()
        AlertListCard(
            items: pending.items, limit: AlertListLimit.rows,
            seeAllIdentifier: "alerts.records.seeAll", row: row
        )
    }

    private func row(_ item: RecordPending.Item) -> some View {
        let who = BidiIsolate.wrap(clientNames[item.clientID] ?? "")
        let service = BidiIsolate.wrap(item.serviceName)
        let day = formatters.recentDate(item.date, now: now)
        let isDraft = item.kind == .draft
        return AlertRow(
            icon: .register, area: .clients,
            title: Text(isDraft ? "alerts.records.draft.title" : "alerts.records.unwritten.title"),
            message: Text(spoken: isDraft
                ? LocalizedStringResource(
                    "alerts.records.draft.message", defaultValue: "\(who) · \(service), started \(day)."
                )
                : LocalizedStringResource(
                    "alerts.records.unwritten.message",
                    defaultValue: "\(who) · \(service), \(day). Nothing written yet."
                ), locale: locale),
            identifier: "alerts.records.\(item.id)",
            opening: .perform(hint: Text(isDraft ? "home.records.continue" : "home.records.register")) { onOpen(item) }
        )
    }
}
