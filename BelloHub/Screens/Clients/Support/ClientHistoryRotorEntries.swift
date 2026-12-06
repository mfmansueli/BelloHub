//
//  ClientHistoryRotorEntries.swift
//  BelloHub
//

import Foundation

/// The client record's "History" rotor: line to line through the lines the History shows, in their order (D128: one
/// timeline, the chip's lines, the new ones first when she came from "Para ver"), past the cards between them. Each
/// stop's id is the line's `RecordTimelineItem.id`, which is also the row's id in the history's lazy stack.
enum ClientHistoryRotorEntries {
    static func lines(_ items: [RecordTimelineItem], formatters: Formatters, now: Date) -> [RotorEntry] {
        let locale = formatters.locale
        return items.map { item in
            RotorEntry(id: item.id, label: SpokenLabel.join(parts(item, formatters: formatters, now: now),
                                                            locale: locale))
        }
    }

    private static func parts(_ item: RecordTimelineItem, formatters: Formatters, now: Date) -> [String?] {
        let locale = formatters.locale
        let new = item.isNew ? LocalizedStringResource("clientRecord.timeline.toSee").resolved(in: locale) : nil
        switch item.content {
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
        case .checkin(let checkin):
            return [checkinKind(locale), formatters.recentDate(checkin.sentAt, now: now),
                    checkin.feeling.title.resolved(in: locale)]
        case .waitingCheckin(_, let feeling, _, let sentAt):
            return [checkinKind(locale), formatters.recentDate(sentAt, now: now), feeling.title.resolved(in: locale),
                    new]
        case .healthForm, .formAnswer, .formLink, .clientSent, .consentSigned:
            return answerParts(item, formatters: formatters, now: now)
        case .change(let change, let firstName):
            return [RecordChangeWording.title(change, firstName: firstName, locale: locale), change.name,
                    formatters.recentDate(change.to.date, now: now)]
        }
    }

    /// The lines under Answers: forms, answers, links and what the client sent or signed.
    private static func answerParts(_ item: RecordTimelineItem, formatters: Formatters, now: Date) -> [String?] {
        let locale = formatters.locale
        switch item.content {
        case .healthForm:
            let new = item.isNew ? LocalizedStringResource("clientRecord.timeline.toSee").resolved(in: locale) : nil
            return [
                LocalizedStringResource("clientRecord.timeline.kind.healthForm").resolved(in: locale),
                item.date == .distantPast ? nil : formatters.recentDate(item.date, now: now), new
            ]
        case .formAnswer(let answer):
            let review = item.isNew
                ? LocalizedStringResource("clientRecord.timeline.toReview").resolved(in: locale) : nil
            return [formatters.recentDate(answer.at, now: now), answer.formTitle, review]
        case .formLink(let link):
            let state: LocalizedStringResource = link.isShared
                ? "clientRecord.link.shared" : "clientRecord.link.created"
            return [link.formTitle, state.resolved(in: locale)]
        case .clientSent(let line):
            return [LocalizedStringResource("clientRecord.timeline.clientSent").resolved(in: locale),
                    formatters.recentDate(line.at, now: now)]
        case .consentSigned(let consent):
            return [consent.label ?? consent.kind.title.resolved(in: locale),
                    LocalizedStringResource("health.consent.status.signed").resolved(in: locale)]
        default:
            return []
        }
    }

    private static func checkinKind(_ locale: Locale) -> String {
        LocalizedStringResource("clientRecord.timeline.kind.checkin").resolved(in: locale)
    }
}
