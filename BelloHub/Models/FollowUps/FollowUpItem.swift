//
//  FollowUpItem.swift
//  BelloHub
//

import Foundation

/// One pending reason for one client in the follow-up queue: why (`reason`), since when (`due`), what the next action
/// opens, and where its message stands.
struct FollowUpItem: Identifiable, Equatable, Sendable {
    let kind: FollowUpKind
    let clientID: UUID
    /// Names this occurrence of the reason (a reminder of one visit, a return due after one last visit), so a decision
    /// about it never hides the next one.
    let occurrence: String
    /// The day it became due, or the visit's start for reminders and check-ins.
    let due: Date
    let reason: FollowUpReason
    var appointmentID: UUID?
    var recordID: UUID?
    /// The reaction note a follow-up is about; "Open the note" opens it.
    var incidentID: UUID?
    var serviceName: String?
    /// The service "Book" starts with: the one a return or a "not back" is about (WORK-16), or a plan's service.
    var serviceID: UUID?
    /// The treatment plan a booking from this reason belongs to (D62-9).
    var sessionPlanID: UUID?
    /// The day "Book" opens on: the day the plan's session became due (New appointment opens today when that is past).
    var suggestedDay: Date?
    var delivery: MessageDeliveryState = .readyToSend

    var id: String { occurrence }
}
