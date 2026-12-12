//
//  RecordPendingSection.swift
//  BelloHub
//

import SwiftUI

/// "To finish" in Alerts (CV-EN1): every record still owed (`RecordPending`), one row each with the client's face and
/// name, three before "See all". A draft says its service and the day it was started, with "Continue"; a completed
/// booking with nothing written says its service and day. Each row opens Register where it ends (CV-R4, I19). The same
/// visit is never listed twice, here or between Home and Alerts.
struct RecordPendingSection: View {
    let pending: RecordPending
    let clientNames: [UUID: String]
    let formatters: Formatters
    let now: Date
    let onOpen: (RecordPending.Item) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(title: "alerts.section.toFinish").motionRow()
        AlertListCard(
            items: pending.items, limit: AlertListLimit.rows,
            seeAllIdentifier: "alerts.records.seeAll", row: row
        )
    }

    private func row(_ item: RecordPending.Item) -> some View {
        let name = clientNames[item.clientID]
            ?? LocalizedStringResource("calendar.visit.unknownClient").resolved(in: locale)
        let isDraft = item.kind == .draft
        return Button { onOpen(item) } label: {
            PersonRow(name: name, person: .client(item.clientID), accessories: isDraft ? [] : [.chevron]) {
                Text(spoken: details(item), locale: locale)
                if !isDraft { Text("alerts.records.unwritten.title") }
            } badges: {
                // CV-EN1: a draft's "Continue" is the board's pill, under the words (ROW-1: no word at a row's end) and
                // in the one small glass of the app, like "Send" on the To send rows. It does what the whole row does;
                // VoiceOver hears one element with the row's action.
                if isDraft {
                    Button { onOpen(item) } label: { Text("home.records.continue") }
                        .buttonStyle(.belloCompactSecondary)
                        .accessibilityIdentifier("alerts.records.continue.\(item.id)")
                }
            }
            .padding(.horizontal, Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text(isDraft ? "home.records.continue.hint" : "home.records.register.hint"))
        .accessibilityIdentifier("alerts.records.\(item.id)")
    }

    /// "Facial · draft from Dec 3" for a draft; "Facial · yesterday" for a visit with nothing written.
    private func details(_ item: RecordPending.Item) -> String {
        let service = BidiIsolate.wrap(item.serviceName)
        let day = formatters.recentDate(item.date, now: now)
        guard item.kind == .draft else { return "\(service) · \(day)" }
        return LocalizedStringResource("alerts.draft.subtitle", defaultValue: "\(service) · draft from \(day)")
            .resolved(in: locale)
    }
}
