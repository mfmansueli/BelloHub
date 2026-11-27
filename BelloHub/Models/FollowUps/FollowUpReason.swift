//
//  FollowUpReason.swift
//  BelloHub
//

import Foundation

/// The facts behind one suggestion, from her own visits and services only (routine-a item 12): no clinical inference,
/// no promise. `FollowUpReasonText` turns them into the sentence she reads.
enum FollowUpReason: Equatable, Sendable {
    /// A visit coming up; reminders are ready from the evening before.
    case reminder(visitStart: Date, serviceName: String)
    /// She chose "Finish later" on a visit; these steps are still open.
    case unfinishedVisit(serviceName: String, openSteps: [VisitClosing.Step])
    /// A reaction note of this day still asks her to follow up with the client (JOURNEY-14).
    case reactionFollowUp(occurredAt: Date)
    /// A visit of today or yesterday.
    case postVisit(visitStart: Date, serviceName: String)
    /// The follow-up interval of the last visit has passed (the "Come back in" on its record, else the service's) and
    /// nothing is booked.
    case returnDue(serviceName: String, intervalWeeks: Int?, lastVisit: Date)
    /// The next session of her treatment plan is due by the plan's own interval and nothing is booked for it (D62-9).
    case planSessionDue(planName: String, session: Int, totalSessions: Int)
    /// Nothing booked since the last visit, this many days ago.
    case notBack(daysSinceLastVisit: Int)
    case birthday(date: Date, isToday: Bool)
}
