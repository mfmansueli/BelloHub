//
//  FollowUp.swift
//  BelloHub
//

import Foundation

/// A client whose recommended return date has arrived.
struct FollowUp: Equatable, Identifiable, Sendable {
    /// The session of her treatment plan that is due (D62-9), when the return comes from a plan.
    struct PlanSession: Equatable, Sendable {
        let planID: UUID
        /// The plan's name as she reads it (`SessionPlan.title`).
        let planName: String
        let serviceID: UUID?
        let session: Int
        let totalSessions: Int
    }

    var id: UUID { clientID }
    let clientID: UUID
    let serviceName: String
    let lastVisit: Date
    /// The day the follow-up became due.
    let dueSince: Date
    let daysSinceLastVisit: Int
    /// The interval that made it due, in weeks (the reason she reads, routine-a item 12): the "Come back in" she chose
    /// on the visit's record, else the service's follow-up interval, or the plan's interval.
    var intervalWeeks: Int?
    /// Set when a plan's next session is due; nil for a return after a single visit.
    var plan: PlanSession?
    /// The service of that last visit, so "Book" starts on the service that is due (WORK-16). Nil when it is gone or
    /// the visit had none.
    var serviceID: UUID?
}
