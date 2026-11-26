//
//  ClientProfileBuilderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientProfileBuilder")
struct ClientProfileBuilderTests {
    private let calendar = TestClock.calendar()
    private let client = makeListedClient(name: "Ana Costa")

    private func snapshot(
        appointments: [Appointment] = [], plans: [SessionPlan] = [], marks: [RecordMark] = [],
        forms: [HealthForm] = [], consents: [ConsentRecord] = []
    ) -> ClientProfileSnapshot {
        ClientProfileBuilder.make(
            ClientProfileBuilder.Input(
                client: client, appointments: appointments, plans: plans, marks: marks, forms: forms,
                consents: consents
            ),
            now: TestClock.now, calendar: calendar
        )
    }

    private func plan(
        _ name: String, total: Int = 6, started days: Int = -100, ending: SessionPlanEnding? = nil
    ) -> SessionPlan {
        SessionPlan(
            id: UUID(), clientID: client.id, name: name, totalSessions: total, intervalWeeks: 4,
            startDate: TestClock.days(days), remindToRebook: true, ending: ending
        )
    }

    @Test("The last visit is the latest completed one; the next is the soonest that still holds time")
    func lastAndNext() {
        let appointments = [
            makeAppointment(clientID: client.id, daysFromNow: -60, serviceName: "Old"),
            makeAppointment(clientID: client.id, daysFromNow: -20, serviceName: "Latest"),
            makeAppointment(clientID: client.id, daysFromNow: -2, status: .cancelled, serviceName: "Cancelled"),
            makeAppointment(clientID: client.id, daysFromNow: 9, status: .booked, serviceName: "Later"),
            makeAppointment(clientID: client.id, daysFromNow: 3, status: .confirmed, serviceName: "Soon"),
            makeAppointment(clientID: UUID(), daysFromNow: 1, status: .booked, serviceName: "Someone else")
        ]

        let result = snapshot(appointments: appointments)

        #expect(result.lastVisit?.serviceName == "Latest")
        #expect(result.nextAppointment?.serviceName == "Soon")
    }

    @Test("A client with no history has no last visit and no next appointment")
    func emptyHistory() {
        let result = snapshot()

        #expect(result.lastVisit == nil && result.nextAppointment == nil && result.plan == nil)
        #expect(result.habits.visits == 0)
    }

    @Test("The habits are HabitsCalculator's, for this client only")
    func habitsComeFromTheCalculator() {
        let appointments = (0..<4).map { makeAppointment(clientID: client.id, daysFromNow: -80 + $0 * 14) }
            + [makeAppointment(clientID: UUID(), daysFromNow: -5)]

        let result = snapshot(appointments: appointments)

        #expect(result.habits == HabitsCalculator.habits(
            for: client.id, appointments: appointments, now: TestClock.now, calendar: calendar
        ))
        #expect(result.habits.visits == 4)
    }

    @Test("The plan shown is the most recent one that still has sessions to go")
    func activePlan() {
        let finished = plan("Finished", total: 1, started: -30)
        let running = plan("Skin barrier repair", total: 6, started: -100)
        let oldRunning = plan("Older", total: 6, started: -200)
        let done = makeAppointment(clientID: client.id, daysFromNow: -20, sessionPlanID: finished.id)

        let result = snapshot(appointments: [done], plans: [oldRunning, finished, running])

        #expect(result.plan?.plan.name == "Skin barrier repair")
        #expect(result.plan?.progress.currentSessionNumber == 1)
    }

    @Test("A plan with every session done stays a card until she finishes it, but is not the plan in progress")
    func allDonePlanStaysACard() {
        let allDone = plan("All done", total: 1)
        let done = makeAppointment(clientID: client.id, daysFromNow: -20, sessionPlanID: allDone.id)

        let result = snapshot(appointments: [done], plans: [allDone])

        #expect(result.plan == nil)
        #expect(result.currentPlans.map(\.status) == [.allDone])
        #expect(result.pastPlans.isEmpty)
    }

    @Test("Finished and stopped plans go behind Past plans, newest first")
    func pastPlans() {
        let finished = plan("Finished", started: -300, ending: .finished)
        let stopped = plan("Stopped", started: -100, ending: .stopped)
        let running = plan("Running", started: -10)

        let result = snapshot(plans: [finished, running, stopped])

        #expect(result.plans.map(\.plan.name) == ["Running", "Stopped", "Finished"])
        #expect(result.currentPlans.map(\.plan.name) == ["Running"])
        #expect(result.pastPlans.map(\.plan.name) == ["Stopped", "Finished"])
    }

    @Test("A visit she recorded for a plan counts in its progress")
    func recordedVisitCounts() {
        let running = plan("Running")
        let mark = RecordMark(TreatmentRecord(
            clientID: client.id, serviceName: "Laser", createdAt: TestClock.days(-5), sessionPlanID: running.id
        ))

        #expect(snapshot(plans: [running], marks: [mark]).plan?.progress.completedSessions == 1)
    }

    // MARK: - Chips

    @Test("The labels under her name: tags first, then what the history and her settings say")
    func chips() {
        let vip = Tag(id: UUID(), name: "VIP", colorToken: "rose", position: 0)
        var stopped = makeListedClient(name: "Ana", tagIDs: [vip.id, UUID()])
        stopped.onlineBookingStopped = true
        stopped.isArchived = true
        let habits = HabitsCalculator.habits(
            for: stopped.id,
            appointments: (0..<4).map { makeAppointment(clientID: stopped.id, daysFromNow: -90 + $0) }
                + (0..<3).map { makeAppointment(clientID: stopped.id, daysFromNow: -40 + $0, status: .noShow) },
            now: TestClock.now, calendar: calendar
        )

        let chips = ClientProfileChip.chips(for: stopped, habits: habits, tagsByID: [vip.id: vip])

        #expect(chips == [.tag("VIP"), .cancelsOften, .noShows(3), .onlineBookingStopped, .archived])
    }

    @Test("A client with a clean history and no tags has no labels")
    func noChips() {
        let habits = HabitsCalculator.habits(for: client.id, appointments: [], now: TestClock.now, calendar: calendar)

        #expect(ClientProfileChip.chips(for: client, habits: habits, tagsByID: [:]).isEmpty)
    }
}
