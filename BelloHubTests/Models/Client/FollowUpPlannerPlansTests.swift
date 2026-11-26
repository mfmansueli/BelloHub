//
//  FollowUpPlannerPlansTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The treatment plans' part of the return rules (D62-9, WORK-01): a plan's session due with nothing booked is the
/// client's return, and a visit of a running plan with its reminder on follows the plan's rhythm, not the service's.
@Suite("FollowUpPlanner plans")
struct FollowUpPlannerPlansTests {
    private let calendar = TestClock.calendar()
    private let service = makeService(name: "Laser", followUpWeeks: 2)

    private func due(_ client: Client, _ appointments: [Appointment], plans: [SessionPlan]) -> [FollowUp] {
        FollowUpPlanner.dueFollowUps(
            clients: [client], appointments: appointments, services: [service], plans: plans, now: TestClock.now,
            calendar: calendar
        )
    }

    private func plan(_ client: Client, weeks: Int, remind: Bool = true) -> SessionPlan {
        SessionPlan(
            clientID: client.id, name: "Legs", serviceID: service.id, serviceName: service.name, totalSessions: 6,
            intervalWeeks: weeks, startDate: TestClock.days(-80), remindToRebook: remind
        )
    }

    private func visit(_ client: Client, daysAgo: Int, plan: SessionPlan?) -> Appointment {
        makeAppointment(clientID: client.id, daysFromNow: -daysAgo, serviceID: service.id, sessionPlanID: plan?.id)
    }

    @Test("A plan's session due is the client's return, with the plan, the session and the plan's interval")
    func planSessionIsTheReturn() throws {
        let client = makeClient()
        let plan = plan(client, weeks: 4)
        let result = due(client, [visit(client, daysAgo: 30, plan: plan)], plans: [plan])

        let followUp = try #require(result.first)
        #expect(result.count == 1)
        #expect(followUp.intervalWeeks == 4)
        #expect(followUp.daysSinceLastVisit == 30)
        #expect(followUp.plan == FollowUp.PlanSession(
            planID: plan.id, planName: "Legs", serviceID: service.id, session: 2, totalSessions: 6
        ))
    }

    @Test("A visit of a running plan with its reminder on waits for the plan's interval, not the service's")
    func planRhythmWins() {
        let client = makeClient()
        let plan = plan(client, weeks: 6)

        // The service alone would make her due after 2 weeks; the plan says 6.
        #expect(due(client, [visit(client, daysAgo: 20, plan: plan)], plans: [plan]).isEmpty)
    }

    @Test("With the plan's reminder off, the service's own return applies again")
    func reminderOffFallsBack() throws {
        let client = makeClient()
        let plan = plan(client, weeks: 6, remind: false)
        let followUp = try #require(due(client, [visit(client, daysAgo: 20, plan: plan)], plans: [plan]).first)

        #expect(followUp.plan == nil)
        #expect(followUp.intervalWeeks == 2)
    }

    @Test("An archived client, or one who asked for no messages, gets no plan reminder")
    func unreachableClients() {
        let archived = makeClient(isArchived: true)
        let quiet = makeClient(remindersEnabled: false)
        for client in [archived, quiet] {
            let plan = plan(client, weeks: 4)
            #expect(due(client, [visit(client, daysAgo: 30, plan: plan)], plans: [plan]).isEmpty)
        }
    }
}
