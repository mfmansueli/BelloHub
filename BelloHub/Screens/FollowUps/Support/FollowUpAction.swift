//
//  FollowUpAction.swift
//  BelloHub
//

import Foundation

/// What the next action of a queue item opens (routine-a item 5): a message sheet with the text ready, the new
/// appointment sheet, or the visit's closing. One owner, so the queue and Home never disagree. Pure.
enum FollowUpAction: Equatable, Sendable {
    case sheet(AgendaSheet)
    case resumeVisit(TreatmentFlowRequest)
    /// The reaction note itself (JOURNEY-14): what happened, Message, Book a check visit, and "Follow up" to close it.
    case record(RecordSheet)

    /// The item's main action.
    static func primary(for item: FollowUpItem) -> FollowUpAction? {
        switch item.kind {
        case .reminder:
            return item.appointmentID.map { .sheet(.message(appointmentID: $0)) }
        case .postVisit:
            // "Check in" after a visit opens with the aftercare message picked (FT-11), not the visit's own choice.
            return item.appointmentID.map { .sheet(.message(appointmentID: $0, suggested: .aftercare)) }
        case .unfinishedVisit:
            guard let recordID = item.recordID else { return nil }
            return .resumeVisit(TreatmentFlowRequest(
                clientID: item.clientID, appointmentID: item.appointmentID, resumeRecordID: recordID
            ))
        case .reactionFollowUp:
            return item.incidentID.map { .record(.incidentDetail(clientID: item.clientID, incidentID: $0)) }
        case .returnDue:
            let request = ClientMessageRequest(
                clientID: item.clientID, kind: .followUp(serviceName: item.serviceName ?? "")
            )
            return .sheet(.clientMessage(request))
        case .notBack:
            return .sheet(.clientMessage(ClientMessageRequest(clientID: item.clientID, kind: .winBack)))
        case .birthday:
            return .sheet(.clientMessage(ClientMessageRequest(clientID: item.clientID, kind: .birthday)))
        }
    }

    /// Whether the row has its ⋯ menu: something in it besides the main button ("I sent it", "Book", "Open
    /// appointment", "Finish closing", "Later" and "Dismiss"). A reaction note has nothing more to offer.
    static func hasMenu(_ item: FollowUpItem) -> Bool {
        offersMarkSent(item) || offersBooking(item) || openableVisit(item) != nil || item.kind == .unfinishedVisit
            || item.kind.canBeSetAside
    }

    /// "Open appointment" in a reminder's menu: the visit it is about, so the reminder row has its ⋯ like every other
    /// row (canvas inicio-2026-12) even before a chat was opened.
    static func openableVisit(_ item: FollowUpItem) -> UUID? {
        item.kind == .reminder ? item.appointmentID : nil
    }

    /// "Book" in the ⋯ menu, for the reasons that end in a new visit.
    static func offersBooking(_ item: FollowUpItem) -> Bool {
        item.kind == .returnDue || item.kind == .notBack
    }

    /// Reasons whose message can be marked as sent by her once the chat was opened.
    static func offersMarkSent(_ item: FollowUpItem) -> Bool {
        item.delivery.isOpened && item.kind != .unfinishedVisit
    }

    /// The main action's title.
    static func title(for kind: FollowUpKind) -> LocalizedStringResource {
        switch kind {
        case .reminder: LocalizedStringResource("followUpQueue.action.remind", defaultValue: "Send reminder")
        case .unfinishedVisit: LocalizedStringResource("followUpQueue.action.continue", defaultValue: "Continue")
        case .reactionFollowUp: LocalizedStringResource("followUpQueue.action.openNote", defaultValue: "Open the note")
        case .postVisit: LocalizedStringResource("followUpQueue.action.checkIn", defaultValue: "Check in")
        case .returnDue, .notBack: LocalizedStringResource("followUpQueue.action.message", defaultValue: "Message")
        case .birthday: LocalizedStringResource("followUpQueue.action.wishes", defaultValue: "Send wishes")
        }
    }
}
