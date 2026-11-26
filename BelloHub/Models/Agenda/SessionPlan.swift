//
//  SessionPlan.swift
//  BelloHub
//

import Foundation

/// A series of sessions of one service that she plans with a client (D62-9): how many, how far apart, her own notes,
/// and whether the queue reminds her to rebook. An organizer, never a protocol: the app suggests no number, interval
/// or product of its own, and the plan says nothing about results. No prices, just the rhythm.
///
/// Where the client is in it comes from the visits linked to it (`SessionPlanProgress`): bookings with this
/// `sessionPlanID`, and visits she recorded with it. Lives in the vault with the rest of the record; `name` and
/// `notes` are sealed (docs/05-DATA-MODEL.md section 1), the rhythm and the links stay in the clear for the reminders.
struct SessionPlan: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var clientID: UUID
    /// Her own name for the plan ("Legs, spring"). Empty means the service's name is the plan's name.
    var name: String
    var serviceID: UUID?
    /// Copied when she chose the service, which may be renamed or deleted later. Nil on plans from before a plan had
    /// a service.
    var serviceName: String?
    var totalSessions: Int
    var intervalWeeks: Int
    var startDate: Date
    var remindToRebook: Bool
    /// Sessions done before the plan was written in the app (she starts using Bello Hub halfway through a series).
    /// They count as done, without a date. Nil on older plans: none.
    var sessionsBefore: Int?
    /// Her notes about the plan, in her words. Sealed.
    var notes: String?
    /// When she finished or stopped it; nil while it runs.
    var endedAt: Date?
    var ending: SessionPlanEnding?

    init(
        id: UUID = UUID(), clientID: UUID, name: String, serviceID: UUID? = nil, serviceName: String? = nil,
        totalSessions: Int, intervalWeeks: Int, startDate: Date, remindToRebook: Bool, sessionsBefore: Int? = nil,
        notes: String? = nil, endedAt: Date? = nil, ending: SessionPlanEnding? = nil
    ) {
        self.id = id
        self.clientID = clientID
        self.name = name
        self.serviceID = serviceID
        self.serviceName = serviceName
        self.totalSessions = totalSessions
        self.intervalWeeks = intervalWeeks
        self.startDate = startDate
        self.remindToRebook = remindToRebook
        self.sessionsBefore = sessionsBefore
        self.notes = notes
        self.endedAt = endedAt
        self.ending = ending
    }

    /// The name she reads everywhere: hers, else the service's.
    var title: String {
        let own = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return own.isEmpty ? (serviceName ?? "") : own
    }

    /// She finished or stopped it.
    var isEnded: Bool { ending != nil }
}
