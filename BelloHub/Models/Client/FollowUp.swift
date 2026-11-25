//
//  FollowUp.swift
//  BelloHub
//

import Foundation

/// A client whose recommended return date has arrived.
struct FollowUp: Equatable, Identifiable, Sendable {
    var id: UUID { clientID }
    let clientID: UUID
    let serviceName: String
    let lastVisit: Date
    /// The day the follow-up became due.
    let dueSince: Date
    let daysSinceLastVisit: Int
    /// The interval that made it due, in weeks (the reason she reads, routine-a item 12): the "Come back in" she chose
    /// on the visit's record, else the service's follow-up interval.
    var intervalWeeks: Int?
    /// The service of that last visit, so "Book" starts on the service that is due (WORK-16). Nil when it is gone or
    /// the visit had none.
    var serviceID: UUID?
}
