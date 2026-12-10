//
//  AgendaRoute.swift
//  BelloHub
//

import Foundation

/// Where an agenda screen can push, shared by the Home, Calendar and Clients stacks so a visit opens the same way
/// from everywhere. Each stack adds `.agendaDestinations()` to its root.
enum AgendaRoute: Hashable, Sendable {
    /// 3.2 Appointment.
    case appointment(id: UUID)
    /// 2.6 WeekGlance.
    case weekGlance
    /// 2.7 The follow-up queue (routine-a item 5), on one of its filters.
    case followUps(FollowUpFilter)
    /// 2.8 Win back: the queue on "Not back".
    case winBack
    /// 4.8 One treatment plan of a client; a new plan when `planID` is nil.
    case sessionPlan(clientID: UUID, planID: UUID? = nil)
    /// 4.11 NoShowHistory of one client.
    case noShowHistory(clientID: UUID)
    /// 2.10 BookingRequest, by the server's booking id.
    case bookingRequest(id: String)
    /// 2.11 RescheduleRequest, by the server's request id.
    case rescheduleRequest(id: String)
    /// 2.9 Waitlist.
    case waitlist
    /// 4.1 The client's record, opened from an appointment or Home.
    case clientRecord(clientID: UUID)
    /// 4.5 One health form's answers, opened from an alert (a health form she sent, D173).
    case healthAnswer(clientID: UUID, formID: UUID)
    /// "See all" of the send queue (D176), from Alerts.
    case sendQueue
    /// The review of one answer to one of her forms (P6, F12, F16): from Alerts' "Answers to review" and from a tapped
    /// notice about it.
    case formResponse(clientID: UUID, responseID: UUID)
    /// The signed copy of a consent signed by link (D231), from Alerts' "Answers to review": opening it marks it seen.
    case consentCopy(clientID: UUID, consentID: UUID)
}
