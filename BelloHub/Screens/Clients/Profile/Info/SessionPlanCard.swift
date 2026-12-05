//
//  SessionPlanCard.swift
//  BelloHub
//

import SwiftUI

/// One treatment plan on the client's record ("Legs, spring · Session 3 of 6 · every 4 weeks"), with a segment for each
/// session (D161 A2). Tapping opens the plan (4.8), where she books the next session, edits, finishes or stops it.
struct SessionPlanCard: View {
    let entry: ClientProfileSnapshot.PlanEntry
    let formatters: Formatters
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: Spacing.row) {
                ListRowContent(title: Text(verbatim: entry.plan.title), accessories: [.chevron]) {
                    IconTile(icon: .layers, area: .clients)
                } details: {
                    Text(spoken: progress, locale: locale)
                }
                SegmentedProgress(
                    done: entry.progress.completedSessions, current: entry.progress.currentSessionNumber,
                    total: entry.progress.totalSessions
                )
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .belloCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientProfile.plan.openHint"))
        .accessibilityIdentifier("clientProfile.plan.\(entry.plan.id.uuidString)")
    }

    private var progress: LocalizedStringResource {
        let total = entry.progress.totalSessions
        guard let session = entry.progress.currentSessionNumber else {
            return LocalizedStringResource(
                "clientProfile.plan.allDone", defaultValue: "All \(total) sessions done"
            ).localized(in: locale)
        }
        let every = formatters.weeks(entry.plan.intervalWeeks)
        return LocalizedStringResource(
            "clientProfile.plan.progress", defaultValue: "Session \(session) of \(total) · every \(every)"
        ).localized(in: locale)
    }
}
