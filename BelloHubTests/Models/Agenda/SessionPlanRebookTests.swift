//
//  SessionPlanRebookTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Remind me to rebook" (D62-9): a plan's next session is due by her own interval and nothing is booked for it.
@Suite("SessionPlanRebook")
struct SessionPlanRebookTests {
    private let calendar = TestClock.calendar()
    private let clientID = UUID()
    private let serviceID = UUID()

    private func plan(
        total: Int = 6, weeks: Int = 4, started: Int = -60, remind: Bool = true, ending: SessionPlanEnding? = nil
    ) -> SessionPlan {
        SessionPlan(
            clientID: clientID, name: "", serviceID: serviceID, serviceName: "Laser", totalSessions: total,
            intervalWeeks: weeks, startDate: TestClock.days(started), remindToRebook: remind,
            endedAt: ending.map { _ in TestClock.days(-1) }, ending: ending
        )
    }

    private func visit(
        _ plan: SessionPlan?, daysFromNow: Int, status: AppointmentStatus = .completed, serviceID: UUID? = nil
    ) -> Appointment {
        makeAppointment(
            clientID: clientID, daysFromNow: daysFromNow, status: status, serviceID: serviceID ?? self.serviceID,
            sessionPlanID: plan?.id
        )
    }

    private func due(_ plans: [SessionPlan], _ appointments: [Appointment]) -> [SessionPlanRebook.Due] {
        SessionPlanRebook.due(
            plans: plans, appointments: appointments, marks: [], now: TestClock.now, calendar: calendar
        )
    }

    @Test("The interval after the last session has passed and nothing is booked: the next session is due")
    func dueAfterTheInterval() throws {
        let plan = plan()
        let result = try #require(due([plan], [visit(plan, daysFromNow: -35)]).first)

        #expect(result.session == 2)
        #expect(result.dueSince == calendar.startOfDay(for: TestClock.days(-7)))
        #expect(result.lastVisit.map { calendar.isDate($0, inSameDayAs: TestClock.days(-35)) } == true)
    }

    @Test("Before the interval has passed nothing is due")
    func notYet() {
        let plan = plan()
        #expect(due([plan], [visit(plan, daysFromNow: -10)]).isEmpty)
    }

    @Test("A plan with no session yet is due from its start")
    func firstSession() throws {
        let plan = plan(started: -3)
        let result = try #require(due([plan], []).first)

        #expect(result.session == 1)
        #expect(result.lastVisit == nil)
    }

    @Test("A session booked for the plan stops the reminder")
    func bookedForThePlan() {
        let plan = plan()
        #expect(due([plan], [visit(plan, daysFromNow: -35), visit(plan, daysFromNow: 5, status: .booked)]).isEmpty)
    }

    @Test("An upcoming visit of the plan's service counts as booked even when it is not linked")
    func unlinkedVisitOfTheService() {
        let plan = plan()
        #expect(due([plan], [visit(plan, daysFromNow: -35), visit(nil, daysFromNow: 5, status: .booked)]).isEmpty)
    }

    @Test("An upcoming visit of another service does not stop the reminder")
    func visitOfAnotherService() {
        let plan = plan()
        let other = visit(nil, daysFromNow: 5, status: .booked, serviceID: UUID())
        #expect(due([plan], [visit(plan, daysFromNow: -35), other]).count == 1)
    }

    @Test("No reminder when she turned it off, ended the plan, or every session is done")
    func quietPlans() {
        let off = plan(remind: false)
        let stopped = plan(ending: .stopped)
        let short = plan(total: 1)
        let visits = [visit(off, daysFromNow: -35), visit(stopped, daysFromNow: -35), visit(short, daysFromNow: -35)]

        #expect(due([off, stopped, short], visits).isEmpty)
    }

    @Test("The soonest due comes first")
    func soonestFirst() {
        let late = plan(weeks: 2)
        let early = plan(weeks: 1)
        let result = due([late, early], [visit(late, daysFromNow: -20), visit(early, daysFromNow: -20)])

        #expect(result.map(\.plan.id) == [early.id, late.id])
    }
}
