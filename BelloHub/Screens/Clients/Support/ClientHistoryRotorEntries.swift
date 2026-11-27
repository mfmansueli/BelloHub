//
//  ClientHistoryRotorEntries.swift
//  BelloHub
//

import Foundation

/// The client record's "History" rotor: line to line through the history in the order it is shown (the last visit,
/// then every other line, newest first), past the photos and check-ins between them. Each stop's id is the line's
/// `ClientTimelineEntry.id`, which is also the row's id in the history's lazy stack.
enum ClientHistoryRotorEntries {
    static func lines(_ timeline: ClientTimeline, formatters: Formatters, now: Date) -> [RotorEntry] {
        let locale = formatters.locale
        let shown = (timeline.lastVisit.map { [ClientTimelineEntry.visit($0)] } ?? []) + timeline.linesAfterLastVisit
        return shown.map { entry in
            let label = SpokenLabel.join(parts(entry, formatters: formatters, now: now), locale: locale)
            return RotorEntry(id: entry.id, label: label)
        }
    }

    private static func parts(_ entry: ClientTimelineEntry, formatters: Formatters, now: Date) -> [String?] {
        let locale = formatters.locale
        switch entry {
        case .visit(let visit):
            let draft = visit.state == .draft ? RecordStatus.draft.title.resolved(in: locale) : nil
            return [
                VisitDateLabel.text(visit.visitDate, formatters: formatters, now: now, locale: locale),
                visit.record.serviceName, draft
            ]
        case .pendingRecord(let appointment):
            return [
                formatters.recentDate(appointment.startsAt, now: now), appointment.serviceName,
                LocalizedStringResource("clientRecord.pending.title").resolved(in: locale)
            ]
        case .notHeld(let appointment):
            let status: LocalizedStringResource = appointment.status == .noShow
                ? "clientRecord.notHeld.noShow" : "clientRecord.notHeld.cancelled"
            return [
                formatters.recentDate(appointment.startsAt, now: now), appointment.serviceName,
                status.resolved(in: locale)
            ]
        case .incident(let incident):
            let severity = incident.severity.title.resolved(in: locale)
            return [formatters.dateTime(incident.occurredAt), severity, incident.symptoms]
        }
    }
}
