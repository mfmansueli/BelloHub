//
//  SessionPlanProgress.swift
//  BelloHub
//

import Foundation

/// Where a client is in a plan of sessions ("session 3 of 6, every 4 weeks"). Pure.
///
/// A session is done when a visit linked to the plan happened: a completed booking with the plan's id, or a finalized
/// record she linked to it (a walk-in, or a booking not marked completed yet). One visit counts once. Sessions she
/// said were done before the plan was written count first, without a date. Bookings linked to the plan that still
/// hold a time are the sessions booked; the rest are suggested at the plan's interval after the last dated one.
struct SessionPlanProgress: Equatable, Sendable {
    struct Step: Equatable, Sendable {
        let number: Int
        /// The visit's day when done or booked, the suggested day otherwise. Nil for a session done before the plan.
        let date: Date?
        let state: SessionStepState
        /// The booking of a session done or booked, when there is one.
        var appointmentID: UUID?
        /// The record of a session she recorded with no booking.
        var recordID: UUID?
    }

    let totalSessions: Int
    let completedSessions: Int
    let bookedSessions: Int
    let steps: [Step]

    var isFinished: Bool {
        completedSessions >= totalSessions
    }

    /// The session that comes next (booked or not), or nil when every session is done: "session 3 of 6".
    var currentSessionNumber: Int? {
        isFinished ? nil : completedSessions + 1
    }

    /// The first session with nothing booked for it, the one "Book session n" books. Nil when every session is done or
    /// booked.
    var sessionToBook: Int? {
        steps.first { $0.state == .current }?.number
    }

    /// When the session to book is suggested: the plan's interval after the last session done or booked, or the
    /// plan's start.
    var nextSuggestedDate: Date? {
        steps.first { $0.state == .current }?.date
    }

    /// The session a booking is, when it is linked to the plan and counts in it.
    func sessionNumber(ofAppointment id: UUID) -> Int? {
        steps.first { $0.appointmentID == id }?.number
    }

    /// The session a record is, when she recorded it for the plan with no booking.
    func sessionNumber(ofRecord id: UUID) -> Int? {
        steps.first { $0.recordID == id }?.number
    }

    private struct Visit {
        let date: Date
        var appointmentID: UUID?
        var recordID: UUID?
    }

    static func make(
        plan: SessionPlan, appointments: [Appointment], marks: [RecordMark] = [], calendar: Calendar
    ) -> SessionPlanProgress {
        let total = max(plan.totalSessions, 1)
        let before = min(max(plan.sessionsBefore ?? 0, 0), total)
        let own = appointments.filter { $0.sessionPlanID == plan.id }
        var counted = Set<UUID>()
        var done: [Visit] = own.filter { $0.status == .completed }.map {
            counted.insert($0.id)
            return Visit(date: $0.startsAt, appointmentID: $0.id)
        }
        let byID = Dictionary(appointments.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for mark in marks where mark.sessionPlanID == plan.id && !mark.isDraft {
            if let appointmentID = mark.appointmentID {
                guard !counted.contains(appointmentID) else { continue }
                counted.insert(appointmentID)
                done.append(Visit(date: byID[appointmentID]?.startsAt ?? mark.visitDate, appointmentID: appointmentID))
            } else {
                done.append(Visit(date: mark.visitDate, recordID: mark.id))
            }
        }
        let dated = Array(done.sorted { $0.date < $1.date }.prefix(total - before))
        let booked = Array(
            own.filter { $0.status.holdsTime && !counted.contains($0.id) }
                .sorted { $0.startsAt < $1.startsAt }
                .prefix(total - before - dated.count)
        )
        var steps: [Step] = (0..<before).map { Step(number: $0 + 1, date: nil, state: .done) }
        steps += dated.map {
            Step(number: steps.count + 1, date: $0.date, state: .done, appointmentID: $0.appointmentID,
                 recordID: $0.recordID)
        }
        for visit in booked {
            steps.append(Step(number: steps.count + 1, date: visit.startsAt, state: .booked, appointmentID: visit.id))
        }
        var anchor = booked.last?.startsAt ?? dated.last?.date
        while steps.count < total {
            let suggested = anchor.flatMap { calendar.date(byAdding: .day, value: plan.intervalWeeks * 7, to: $0) }
                ?? plan.startDate
            let isFirstToBook = !steps.contains { $0.state == .current }
            steps.append(Step(number: steps.count + 1, date: suggested, state: isFirstToBook ? .current : .upcoming))
            anchor = suggested
        }
        return SessionPlanProgress(
            totalSessions: total, completedSessions: before + dated.count, bookedSessions: booked.count, steps: steps
        )
    }
}
