//
//  RecordTimelineBuilder.swift
//  BelloHub
//

import Foundation

/// Builds the record's single History (D128): visits, pending records, bookings that did not happen and reactions
/// (from `ClientTimeline`), the check-ins she kept and the ones still in Alerts, health forms, answers to her forms,
/// the links still waiting and what changed in her own words (board 7G), newest first. Pure.
enum RecordTimelineBuilder {
    struct Input: Sendable {
        var timeline: ClientTimeline = .empty
        var checkins: [ClientCheckin] = []
        /// Check-ins about this client still waiting in Alerts.
        var waitingCheckins: [MailboxMessage] = []
        var forms: [HealthForm] = []
        /// Health forms imported and not opened yet, by form id: they are new.
        var newFormIDs: Set<UUID> = []
        /// When each imported health form arrived, for a form with no signature date.
        var formArrivals: [UUID: Date] = [:]
        var answers: [ClientFormAnswerLine] = []
        /// Answers she has not opened yet (FORMS-C).
        var newAnswerIDs: Set<UUID> = []
        var links: [ClientFormLinkStatus] = []
        var changes: [RecordChange] = []
        /// The client's, for the title of a change.
        var firstName = ""
        /// D188 H6: what the client sent through form links, one line a day.
        var clientSent: [ClientSentLine] = []
        /// D188 H6: consents she signed by link.
        var signedConsents: [ConsentRecord] = []
    }

    static func items(_ input: Input) -> [RecordTimelineItem] {
        var items = input.timeline.entries.map { entry in
            RecordTimelineItem(content: content(of: entry), isNew: false, date: entry.date)
        }
        items += input.checkins.map { RecordTimelineItem(content: .checkin($0), isNew: false, date: $0.sentAt) }
        items += input.waitingCheckins.compactMap { message -> RecordTimelineItem? in
            guard case .checkin(let feeling, let note, _) = message.content else { return nil }
            let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines)
            let sentAt = CheckinKeeping.sentAt(message)
            return RecordTimelineItem(
                content: .waitingCheckin(
                    id: message.id, feeling: CheckinFeeling(rawValue: feeling) ?? .fallback,
                    note: trimmed?.isEmpty == false ? trimmed : nil, sentAt: sentAt
                ),
                isNew: true, date: sentAt
            )
        }
        items += input.forms.map { form in
            RecordTimelineItem(
                content: .healthForm(form), isNew: input.newFormIDs.contains(form.id),
                date: form.signedAt ?? input.formArrivals[form.id] ?? .distantPast
            )
        }
        items += input.answers.map {
            RecordTimelineItem(content: .formAnswer($0), isNew: input.newAnswerIDs.contains($0.id), date: $0.at)
        }
        items += input.links.map { RecordTimelineItem(content: .formLink($0), isNew: false, date: $0.at) }
        items += input.clientSent.map { RecordTimelineItem(content: .clientSent($0), isNew: false, date: $0.at) }
        items += input.signedConsents.map {
            RecordTimelineItem(content: .consentSigned($0), isNew: false, date: $0.effectiveDate)
        }
        // Her own doing, so a change is never new.
        items += input.changes.map {
            RecordTimelineItem(content: .change($0, firstName: input.firstName), isNew: false, date: $0.to.date)
        }
        return items.sorted { ($0.date, $0.id) > ($1.date, $1.id) }
    }

    /// The lines one chip shows; with `newFirst` (she came from "Para ver") the new ones lead, each group still newest
    /// first.
    static func filtered(
        _ items: [RecordTimelineItem], by filter: RecordTimelineFilter, newFirst: Bool = false
    ) -> [RecordTimelineItem] {
        let shown = filter == .all ? items : items.filter { $0.filter == filter }
        guard newFirst else { return shown }
        return shown.filter(\.isNew) + shown.filter { !$0.isNew }
    }

    private static func content(of entry: ClientTimelineEntry) -> RecordTimelineItem.Content {
        switch entry {
        case .visit(let visit): .visit(visit)
        case .pendingRecord(let appointment): .pendingRecord(appointment)
        case .notHeld(let appointment): .notHeld(appointment)
        case .incident(let incident): .incident(incident)
        }
    }
}
