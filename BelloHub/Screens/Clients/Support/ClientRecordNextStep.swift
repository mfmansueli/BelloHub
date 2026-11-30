//
//  ClientRecordNextStep.swift
//  BelloHub
//

import Foundation

/// The record's main action follows the day (CLI-20). On the day of her visit it is "Register visit"; with nothing
/// booked it is "Book the next visit"; with a visit ahead it is a message about that visit (confirm, directions, a
/// change), which opens the visit's own quick replies. "Register visit" stays one tap away whenever it is not the main
/// action (a walk-in, an older visit written now). For a client never seen, with her booking link set up, the
/// record's ⋯ menu also offers to send that link (`offersBookingLink`, D142c: out of the buttons, as the canvas draws
/// them). Pure.
struct ClientRecordNextStep: Equatable, Sendable {
    enum Action: Equatable, Sendable {
        case registerVisit
        case book
        /// 3.6 Message about the visit ahead.
        case messageAbout(appointmentID: UUID)
    }

    let primary: Action
    let secondary: [Action]
    /// A message to the client with her booking link (CLI-18), from the ⋯ menu.
    var offersBookingLink = false

    /// `hasRecordedVisits`: a visit written in the record without an appointment (a walk-in) counts as seen too.
    static func make(
        snapshot: ClientProfileSnapshot, hasRecordedVisits: Bool, hasBookingLink: Bool
    ) -> ClientRecordNextStep {
        if snapshot.todayAppointment != nil {
            return ClientRecordNextStep(primary: .registerVisit, secondary: [])
        }
        if let next = snapshot.nextAppointment {
            return ClientRecordNextStep(primary: .messageAbout(appointmentID: next.id), secondary: [.registerVisit])
        }
        let neverSeen = snapshot.habits.visits == 0 && snapshot.lastVisit == nil && !hasRecordedVisits
        return ClientRecordNextStep(
            primary: .book, secondary: [.registerVisit],
            offersBookingLink: neverSeen && hasBookingLink && !snapshot.client.isArchived
        )
    }
}
