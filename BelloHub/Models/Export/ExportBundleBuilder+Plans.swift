//
//  ExportBundleBuilder+Plans.swift
//  BelloHub
//

import Foundation

/// FT-02: her treatment plans in Export all, ended ones too, as the one-client export lists them (sessions done of the
/// total, the interval, when it started, how and when it ended) and her notes: Export all is her own copy. Sessions
/// done count her completed visits in the plan, the sessions before the app and the record marks, like the plan card.
/// Pure, like the builder.
extension ExportBundleBuilder {
    func plansTable(_ snapshot: ExportSnapshot) -> CSVTable {
        let names = clientNameIndex(snapshot)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = formatters.timeZone
        let marks = snapshot.records.map(RecordMark.init)
        let plans = snapshot.plans.sorted { ($0.startDate, $0.id.uuidString) < ($1.startDate, $1.id.uuidString) }
        let rows = plans.map { plan -> [String] in
            let progress = SessionPlanProgress.make(
                plan: plan, appointments: snapshot.appointments, marks: marks, calendar: calendar
            )
            return [
                names[plan.clientID] ?? "", plan.title, plan.serviceName ?? "",
                formatters.number(progress.completedSessions), formatters.number(progress.totalSessions),
                formatters.weeks(plan.intervalWeeks), formatters.shortDate(plan.startDate),
                plan.ending.map { String(localized: $0.title.localized(in: locale)) } ?? "",
                plan.endedAt.map(formatters.shortDate) ?? "", plan.notes ?? ""
            ]
        }
        return CSVTable(header: [
            "export.csv.client", "export.csv.plan", "export.csv.service", "export.csv.sessionsDone",
            "export.csv.sessions", "export.csv.interval", "export.csv.started", "export.csv.ending",
            "export.csv.endedOn", "export.csv.notes"
        ].map(localized), rows: rows)
    }
}
