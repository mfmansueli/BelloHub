//
//  SessionPlanChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Which plans "Part of a plan" offers (D62-9), and where a plan stands as a whole.
@Suite("SessionPlanChoice")
struct SessionPlanChoiceTests {
    private let calendar = TestClock.calendar()
    private let clientID = UUID()

    private func plan(_ name: String, total: Int = 4, started: Int, ending: SessionPlanEnding? = nil) -> SessionPlan {
        SessionPlan(
            clientID: clientID, name: name, totalSessions: total, intervalWeeks: 2,
            startDate: TestClock.days(started), remindToRebook: true, ending: ending
        )
    }

    @Test("Running plans are offered, newest first; ended and all-done plans are not")
    func runningOnly() {
        let older = plan("Older", started: -90)
        let newer = plan("Newer", started: -10)
        let stopped = plan("Stopped", started: -5, ending: .stopped)
        let allDone = plan("All done", total: 2, started: -60)
        let visits = [-50, -30].map {
            makeAppointment(clientID: clientID, daysFromNow: $0, sessionPlanID: allDone.id)
        }

        let choices = SessionPlanChoice.choices(
            plans: [older, stopped, allDone, newer], appointments: visits, marks: [], calendar: calendar
        )

        #expect(choices.map(\.plan.name) == ["Newer", "Older"])
    }

    @Test("The plan the visit is already in stays offered even when it has ended")
    func keepsTheLinkedPlan() {
        let stopped = plan("Stopped", started: -5, ending: .stopped)

        let choices = SessionPlanChoice.choices(
            plans: [stopped], appointments: [], marks: [], keeping: stopped.id, calendar: calendar
        )

        #expect(choices.map(\.id) == [stopped.id])
    }

    @Test("A new visit in a plan is the first session with nothing booked")
    func nextSession() {
        let running = plan("Running", started: -30)
        let visits = [
            makeAppointment(clientID: clientID, daysFromNow: -20, sessionPlanID: running.id),
            makeAppointment(clientID: clientID, daysFromNow: 3, status: .booked, sessionPlanID: running.id)
        ]

        let choice = SessionPlanChoice.choices(plans: [running], appointments: visits, marks: [], calendar: calendar)

        #expect(choice.first?.nextSession == 3)
    }

    @Test("A plan's status: running, all done, finished or stopped by her")
    func status() {
        let running = plan("Running", total: 2, started: -30)
        let progressNone = SessionPlanProgress.make(plan: running, appointments: [], calendar: calendar)
        let visits = [-20, -10].map {
            makeAppointment(clientID: clientID, daysFromNow: $0, sessionPlanID: running.id)
        }
        let progressAll = SessionPlanProgress.make(plan: running, appointments: visits, calendar: calendar)

        #expect(SessionPlanStatus.of(running, progress: progressNone) == .active)
        #expect(SessionPlanStatus.of(running, progress: progressAll) == .allDone)
        #expect(SessionPlanStatus.of(plan("F", started: -1, ending: .finished), progress: progressNone) == .finished)
        #expect(SessionPlanStatus.of(plan("S", started: -1, ending: .stopped), progress: progressAll) == .stopped)
    }
}
