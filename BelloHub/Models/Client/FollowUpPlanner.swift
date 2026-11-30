//
//  FollowUpPlanner.swift
//  BelloHub
//

import Foundation

/// Who is due to hear from the professional: follow-ups by return interval, clients who have not come back, and
/// birthdays. Pure: `now` and the calendar are inputs, so DST and month ends are tested.
///
/// A client's last visit is her latest completed booking or the latest visit she recorded without one (a walk-in, an
/// earlier visit written later), read from the records' clear marks. The return interval is the "Come back in N
/// weeks" she chose on that visit's record, else the service's follow-up interval. A client in a treatment plan with
/// "Remind me to rebook" on follows the plan's own rhythm instead (`SessionPlanRebook`, D62-9).
enum FollowUpPlanner {
    /// "Haven't returned" starts at this many days since the last visit.
    static let winBackDays = 60
    /// A service with a longer return interval is "not back" only this long after its return was due, so a client
    /// on a 12-week service is never chased as lost while she is not even due (WORK-27).
    static let winBackGraceDays = 30

    /// The days away from which a client counts as "not back", given the return interval of her last visit.
    static func winBackThreshold(returnWeeks: Int?) -> Int {
        max(winBackDays, (returnWeeks ?? 0) * 7 + winBackGraceDays)
    }

    /// Clients whose last visit is at least its return interval ago and who have nothing booked, and clients whose
    /// plan's next session is due with nothing booked for it. Most overdue first. Archived clients and clients who
    /// asked not to be messaged are left out.
    static func dueFollowUps(
        clients: [Client], appointments: [Appointment], services: [Service], marks: [RecordMark] = [],
        plans: [SessionPlan] = [], now: Date, calendar: Calendar
    ) -> [FollowUp] {
        let weeksByService = Dictionary(uniqueKeysWithValues: services.compactMap { service in
            service.followUpWeeks.map { (service.id, $0) }
        })
        let marksByClient = Dictionary(grouping: marks, by: \.clientID)
        let plansByClient = Dictionary(grouping: plans, by: \.clientID)
        return reachable(clients).compactMap { client -> FollowUp? in
            let own = appointments.filter { $0.clientID == client.id }
            let ownMarks = marksByClient[client.id] ?? []
            let ownPlans = plansByClient[client.id] ?? []
            if let due = SessionPlanRebook.due(
                plans: ownPlans, appointments: own, marks: ownMarks, now: now, calendar: calendar
            ).first {
                return planFollowUp(due, clientID: client.id, now: now, calendar: calendar)
            }
            guard let last = lastVisit(own, marks: ownMarks), !hasUpcoming(own, now: now),
                  !followsPlan(last, plans: ownPlans, appointments: own, marks: ownMarks, calendar: calendar),
                  let weeks = last.returnWeeks ?? last.serviceID.flatMap({ weeksByService[$0] }), weeks > 0,
                  let due = calendar.date(byAdding: .day, value: weeks * 7, to: calendar.startOfDay(for: last.date)),
                  due <= now else { return nil }
            return FollowUp(clientID: client.id, serviceName: last.serviceName, lastVisit: last.date, dueSince: due,
                            daysSinceLastVisit: days(from: last.date, to: now, calendar: calendar),
                            intervalWeeks: weeks, serviceID: last.serviceID)
        }
        .sorted { $0.dueSince < $1.dueSince }
    }

    /// Clients whose last visit was at least `winBackThreshold` ago (60 days, later for a long return interval) and
    /// who have nothing booked. Longest away first.
    static func winBack(
        clients: [Client], appointments: [Appointment], services: [Service] = [], marks: [RecordMark] = [],
        now: Date, calendar: Calendar
    ) -> [WinBackCandidate] {
        let weeksByService = Dictionary(
            services.compactMap { service in service.followUpWeeks.map { (service.id, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
        let marksByClient = Dictionary(grouping: marks, by: \.clientID)
        return reachable(clients).compactMap { client -> WinBackCandidate? in
            let own = appointments.filter { $0.clientID == client.id }
            guard let last = lastVisit(own, marks: marksByClient[client.id] ?? []), !hasUpcoming(own, now: now)
            else { return nil }
            let elapsed = days(from: last.date, to: now, calendar: calendar)
            let threshold = winBackThreshold(
                returnWeeks: last.returnWeeks ?? last.serviceID.flatMap { weeksByService[$0] }
            )
            guard elapsed >= threshold else { return nil }
            return WinBackCandidate(
                clientID: client.id, lastVisit: last.date, daysSinceLastVisit: elapsed, thresholdDays: threshold,
                serviceID: last.serviceID
            )
        }
        .sorted { $0.daysSinceLastVisit > $1.daysSinceLastVisit }
    }

    /// Birthdays from today through `daysAhead - 1` days later, soonest first. A 29 February birthday falls on the
    /// 28th in a year that is not a leap year.
    static func birthdays(clients: [Client], now: Date, calendar: Calendar, daysAhead: Int = 7) -> [UpcomingBirthday] {
        let today = calendar.startOfDay(for: now)
        guard let end = calendar.date(byAdding: .day, value: daysAhead, to: today) else { return [] }
        return clients
            .filter { !$0.isArchived }
            .compactMap { client -> UpcomingBirthday? in
                guard let next = client.birthday?.nextOccurrence(onOrAfter: today, calendar: calendar), next < end
                else { return nil }
                return UpcomingBirthday(clientID: client.id, date: next, isToday: next == today)
            }
            .sorted { ($0.date, $0.clientID.uuidString) < ($1.date, $1.clientID.uuidString) }
    }

    // MARK: - Private

    private static func planFollowUp(
        _ due: SessionPlanRebook.Due, clientID: UUID, now: Date, calendar: Calendar
    ) -> FollowUp {
        let plan = due.plan
        let last = due.lastVisit ?? plan.startDate
        return FollowUp(
            clientID: clientID, serviceName: plan.serviceName ?? plan.title, lastVisit: last, dueSince: due.dueSince,
            daysSinceLastVisit: days(from: last, to: now, calendar: calendar), intervalWeeks: plan.intervalWeeks,
            plan: FollowUp.PlanSession(
                planID: plan.id, planName: plan.title, serviceID: plan.serviceID, session: due.session,
                totalSessions: plan.totalSessions
            ),
            serviceID: plan.serviceID
        )
    }

    /// The last visit belongs to a plan that still runs with its reminder on: the plan's rhythm decides when she is
    /// due, so the single-visit return stays quiet.
    private static func followsPlan(
        _ last: PastVisit, plans: [SessionPlan], appointments: [Appointment], marks: [RecordMark], calendar: Calendar
    ) -> Bool {
        guard let planID = last.sessionPlanID, let plan = plans.first(where: { $0.id == planID }),
              plan.remindToRebook else { return false }
        let progress = SessionPlanProgress.make(
            plan: plan, appointments: appointments, marks: marks, calendar: calendar
        )
        return SessionPlanStatus.of(plan, progress: progress).isActive
    }

    private static func reachable(_ clients: [Client]) -> [Client] {
        clients.filter { !$0.isArchived && $0.remindersEnabled }
    }

    /// A visit that happened, as the rules read it.
    private struct PastVisit {
        let date: Date
        let serviceID: UUID?
        let serviceName: String
        /// The "Come back in" she chose on the visit's record.
        let returnWeeks: Int?
        /// The treatment plan the visit counts for.
        var sessionPlanID: UUID?
    }

    /// The day her return is due, for the record's "Suggested return by" (D142c): her last visit plus the "Come back
    /// in N weeks" she chose on its record, else the service's follow-up interval. Nil with no visit or no interval.
    /// A treatment plan's rhythm is the plan card's, not this line's.
    static func suggestedReturn(
        appointments: [Appointment], marks: [RecordMark], services: [Service], calendar: Calendar
    ) -> Date? {
        guard let last = lastVisit(appointments, marks: marks), last.sessionPlanID == nil else { return nil }
        let serviceWeeks = last.serviceID.flatMap { id in services.first { $0.id == id }?.followUpWeeks }
        guard let weeks = last.returnWeeks ?? serviceWeeks, weeks > 0 else { return nil }
        return calendar.date(byAdding: .day, value: weeks * 7, to: calendar.startOfDay(for: last.date))
    }

    /// The latest of her completed bookings and of the visits she recorded with no booking. Drafts are not visits
    /// yet. A booking's return interval comes from the finalized record linked to it.
    private static func lastVisit(_ appointments: [Appointment], marks: [RecordMark]) -> PastVisit? {
        let finalized = marks.filter { !$0.isDraft }
        let weeksByBooking = Dictionary(
            finalized.compactMap { mark in mark.appointmentID.flatMap { id in mark.returnWeeks.map { (id, $0) } } },
            uniquingKeysWith: { first, _ in first }
        )
        let booked = appointments.filter { $0.status == .completed }.map {
            PastVisit(date: $0.startsAt, serviceID: $0.serviceID, serviceName: $0.serviceName,
                      returnWeeks: weeksByBooking[$0.id], sessionPlanID: $0.sessionPlanID)
        }
        let recorded = finalized.filter(\.isWalkInVisit).map {
            PastVisit(date: $0.visitDate, serviceID: $0.serviceID, serviceName: $0.serviceName,
                      returnWeeks: $0.returnWeeks, sessionPlanID: $0.sessionPlanID)
        }
        return (booked + recorded).max { $0.date < $1.date }
    }

    private static func hasUpcoming(_ appointments: [Appointment], now: Date) -> Bool {
        appointments.contains { $0.status.holdsTime && $0.startsAt >= now }
    }

    private static func days(from: Date, to: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: from), to: calendar.startOfDay(for: to)).day ?? 0
    }
}
