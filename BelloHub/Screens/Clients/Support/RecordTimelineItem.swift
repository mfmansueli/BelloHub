//
//  RecordTimelineItem.swift
//  BelloHub
//

import Foundation

/// One line of the record's single History (D128): a visit and everything around it, in one list.
struct RecordTimelineItem: Identifiable, Equatable, Sendable {
    enum Content: Equatable, Sendable {
        case visit(VisitSummary)
        /// A completed booking with no record yet, with "Register".
        case pendingRecord(Appointment)
        /// A cancelled booking or a no-show: never looks like a visit.
        case notHeld(Appointment)
        /// A reaction she noted without a visit.
        case incident(Incident)
        /// A check-in she kept in the record.
        case checkin(ClientCheckin)
        /// A check-in still waiting in Alerts (always new).
        case waitingCheckin(id: String, feeling: CheckinFeeling, note: String?, sentAt: Date)
        case healthForm(HealthForm)
        case formAnswer(ClientFormAnswerLine)
        case formLink(ClientFormLinkStatus)
        /// D188 H6: what the client sent through a form link on one day.
        case clientSent(ClientSentLine)
        /// D188 H6: a consent the client signed by link (no "To see": a signature is done).
        case consentSigned(ConsentRecord)
        /// A field of hers that reads differently now (board 7G), with the client's first name for its title.
        case change(RecordChange, firstName: String)
    }

    let content: Content
    /// Arrived and not looked at yet: the line carries "To see" and goes first when she came from "Para ver".
    let isNew: Bool
    let date: Date

    var id: String {
        switch content {
        case .visit(let visit): "visit.\(visit.id.uuidString)"
        case .pendingRecord(let appointment): "pending.\(appointment.id.uuidString)"
        case .notHeld(let appointment): "notHeld.\(appointment.id.uuidString)"
        case .incident(let incident): "incident.\(incident.id.uuidString)"
        case .checkin(let checkin): "checkin.\(checkin.id.uuidString)"
        case .waitingCheckin(let id, _, _, _): "waitingCheckin.\(id)"
        case .healthForm(let form): "healthForm.\(form.id.uuidString)"
        case .formAnswer(let answer): "formAnswer.\(answer.id.uuidString)"
        case .formLink(let link): "formLink.\(link.id)"
        case .clientSent(let line): "clientSent.\(line.id)"
        case .consentSigned(let consent): "consentSigned.\(consent.id.uuidString)"
        case .change(let change, _): "change.\(change.id)"
        }
    }

    /// The chip that shows it; a change has none of its own and shows under All only.
    var filter: RecordTimelineFilter {
        switch content {
        case .visit, .pendingRecord, .notHeld, .incident: .visits
        case .checkin, .waitingCheckin: .checkins
        case .healthForm, .formAnswer, .formLink, .clientSent, .consentSigned: .answers
        case .change: .all
        }
    }
}
