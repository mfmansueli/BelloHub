//
//  FollowUpQueuePlanTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A treatment plan's session due in the one follow-up queue (D62-9, WORK-01), and what its "Book" opens.
@Suite("FollowUpQueue plans")
struct FollowUpQueuePlanTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)
    private let laser = makeService(name: "Laser", followUpWeeks: nil)

    private func queue(
        _ visits: [Appointment], clients: [Client], plans: [SessionPlan],
        decisions: [String: SendQueueDecision] = [:]
    ) -> FollowUpQueue {
        let digest = AgendaDigest.make(
            AgendaDigest.Input(
                appointments: visits, clients: clients, services: [laser], blocks: [],
                availability: makeAvailability(), prefs: .standard, now: TestClock.now, plans: plans
            ),
            days: days
        )
        return FollowUpQueue.make(FollowUpQueue.Input(
            digest: digest, appointments: visits, clients: clients, messageLogs: [], decisions: decisions,
            closings: [], now: TestClock.now, calendar: days.calendar
        ))
    }

    private struct World {
        let ana: Client
        let plan: SessionPlan
        let visits: [Appointment]
    }

    private func world() -> World {
        let ana = Client(name: "Ana Costa", phoneE164: "+5511955550001", createdAt: TestClock.days(-300))
        let plan = SessionPlan(
            clientID: ana.id, name: "", serviceID: laser.id, serviceName: "Laser", totalSessions: 6,
            intervalWeeks: 4, startDate: TestClock.days(-90), remindToRebook: true
        )
        let visits = [-58, -30].map {
            makeAppointment(clientID: ana.id, daysFromNow: $0, serviceID: laser.id, sessionPlanID: plan.id)
        }
        return World(ana: ana, plan: plan, visits: visits)
    }

    @Test("The plan's session due is a return that names the plan and the session, one occurrence per session")
    func planItem() throws {
        let world = world()
        let (ana, plan, visits) = (world.ana, world.plan, world.visits)
        let item = try #require(queue(visits, clients: [ana], plans: [plan]).rows.first?.primary)

        #expect(item.kind == .returnDue)
        #expect(item.reason == .planSessionDue(planName: "Laser", session: 3, totalSessions: 6))
        #expect(item.occurrence == "planSession:\(plan.id):3")
        #expect(item.serviceID == laser.id && item.sessionPlanID == plan.id)
        #expect(item.suggestedDay == days.calendar.startOfDay(for: TestClock.days(-2)))
        #expect(FollowUpAction.offersBooking(item))
    }

    @Test("Book opens New appointment with the plan's service, the plan and the day it became due")
    func bookOpensThePlansSession() throws {
        let world = world()
        let (ana, plan, visits) = (world.ana, world.plan, world.visits)
        let item = try #require(queue(visits, clients: [ana], plans: [plan]).rows.first?.primary)

        #expect(FollowUpBooking.sheet(for: item) == .newAppointment(
            clientID: ana.id, startsAt: nil,
            prefill: NewAppointmentPrefill(serviceID: laser.id, sessionPlanID: plan.id, day: item.suggestedDay)
        ))
    }

    @Test("A plain return opens New appointment for the client with nothing more")
    func plainReturnBooking() {
        let item = FollowUpItem(
            kind: .returnDue, clientID: UUID(), occurrence: "returnDue:x", due: TestClock.now,
            reason: .returnDue(serviceName: "Laser", intervalWeeks: 4, lastVisit: TestClock.now)
        )

        #expect(FollowUpBooking.sheet(for: item) == .newAppointment(
            clientID: item.clientID, startsAt: nil, prefill: NewAppointmentPrefill()
        ))
    }

    @Test("Setting aside session 3 hides it, and nothing else of the plan")
    func setAside() {
        let world = world()
        let (ana, plan, visits) = (world.ana, world.plan, world.visits)
        let decisions = ["planSession:\(plan.id):3": SendQueueDecision(snoozedUntil: TestClock.days(7))]

        #expect(queue(visits, clients: [ana], plans: [plan], decisions: decisions).rows.isEmpty)
        #expect(queue(visits, clients: [ana], plans: [plan], decisions: [
            "planSession:\(plan.id):2": SendQueueDecision(snoozedUntil: TestClock.days(7))
        ]).rows.count == 1)
    }

    @Test("A session booked for the plan leaves nothing to follow up")
    func bookedSessionIsQuiet() {
        let world = world()
        let (ana, plan, visits) = (world.ana, world.plan, world.visits)
        let next = makeAppointment(
            clientID: ana.id, daysFromNow: 4, status: .booked, serviceID: laser.id, sessionPlanID: plan.id
        )

        let rows = queue(visits + [next], clients: [ana], plans: [plan]).rows
        #expect(rows.allSatisfy { $0.primary.kind != .returnDue })
    }
}
