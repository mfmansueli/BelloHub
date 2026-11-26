//
//  RequestNextSteps.swift
//  BelloHub
//

import Foundation

/// What 2.10 offers once she answered a booking request (HOME-04), so the screen never ends on a sentence: after an
/// approval, Open visit (once the visit is on her calendar) and Message <name>; after a decline, Message <name> only,
/// since nothing was booked. The message goes about the visit when there is one, to her client record when the phone
/// is one of her clients, and otherwise straight to a WhatsApp chat with the number the client typed. Pure.
struct RequestNextSteps: Equatable, Sendable {
    enum Message: Equatable, Sendable {
        /// 3.6 MessageClient about the visit (it suggests the booking confirmation).
        case visit(UUID)
        /// A message to her client, not about one visit.
        case client(UUID)
        /// A new person she declined: a WhatsApp chat with the number of the request.
        case whatsApp(phoneE164: String)
    }

    let openVisitID: UUID?
    let message: Message?

    var isEmpty: Bool { openVisitID == nil && message == nil }

    static let none = RequestNextSteps(openVisitID: nil, message: nil)

    static func make(phase: InboxRequestPhase, visitID: UUID?, clientID: UUID?, phone: String) -> RequestNextSteps {
        let number = phone.trimmingCharacters(in: .whitespaces)
        // Only a number WhatsApp can open: a malformed one offers no chat rather than a button that does nothing.
        let chat: Message? = MessageLinks.digits(ofE164: number) == nil ? nil : .whatsApp(phoneE164: number)
        switch phase {
        case .accepted:
            return RequestNextSteps(
                openVisitID: visitID, message: visitID.map(Message.visit) ?? clientID.map(Message.client) ?? chat
            )
        case .declined:
            return RequestNextSteps(openVisitID: nil, message: clientID.map(Message.client) ?? chat)
        case .loading, .missing, .open, .sending, .slotTaken, .withdrawn, .visitChanged:
            return .none
        }
    }
}
