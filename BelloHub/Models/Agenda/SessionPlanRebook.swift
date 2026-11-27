//
//  SessionPlanRebook.swift
//  BelloHub
//

import Foundation

/// "Remind me to rebook" (D62-9): a plan whose next session is due by its own interval and has nothing booked for it.
/// The interval is hers, never the app's. Pure: `now` and the calendar are inputs. `FollowUpPlanner` turns these
/// into the follow-up queue's return reasons, so the plan's reminder uses the queue, Home and the client list that
/// already exist.
enum SessionPlanRebook {
    struct Due: Equatable, Sendable {
        let plan: SessionPlan
        /// The session to book ("session 4 of 6").
        let session: Int
        /// The day the session became due: the plan's interval after the last session done, or the plan's start.
        let dueSince: Date
        /// The last session done with a date, if any.
        let lastVisit: Date?
    }

    /// The plans with a reminder on, not ended, sessions to go, nothing booked for the next one and its day reached.
    /// A visit of the plan's service that holds a time from `now` on counts as booked even when she did not link it
    /// to the plan: the reminder must never ask her to book what is already in the calendar. Soonest due first.
    static func due(
        plans: [SessionPlan], appointments: [Appointment], marks: [RecordMark], now: Date, calendar: Calendar
    ) -> [Due] {
        plans.compactMap { plan -> Due? in
            guard plan.remindToRebook, !plan.isEnded,
                  !hasUpcomingVisit(of: plan, appointments: appointments, now: now) else { return nil }
            let progress = SessionPlanProgress.make(
                plan: plan, appointments: appointments, marks: marks, calendar: calendar
            )
            guard !progress.isFinished, progress.bookedSessions == 0, let session = progress.sessionToBook,
                  let date = progress.nextSuggestedDate else { return nil }
            let day = calendar.startOfDay(for: date)
            guard day <= now else { return nil }
            let last = progress.steps.last { $0.state == .done && $0.date != nil }?.date
            return Due(plan: plan, session: session, dueSince: day, lastVisit: last)
        }
        .sorted { ($0.dueSince, $0.plan.id.uuidString) < ($1.dueSince, $1.plan.id.uuidString) }
    }

    private static func hasUpcomingVisit(of plan: SessionPlan, appointments: [Appointment], now: Date) -> Bool {
        appointments.contains { visit in
            visit.clientID == plan.clientID && visit.status.holdsTime && visit.startsAt >= now
                && (visit.sessionPlanID == plan.id || plan.serviceID == nil || visit.serviceID == plan.serviceID)
        }
    }
}
