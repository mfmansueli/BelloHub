//
//  SessionPlanRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SessionPlanRules")
struct SessionPlanRulesTests {
    private let clientID = UUID()
    private let laser = makeService(name: "Laser", followUpWeeks: 4)

    private func draft(
        serviceID: UUID? = nil, name: String = "", total: Int = 6, weeks: Int = 4, before: Int = 0, notes: String = ""
    ) -> SessionPlanDraft {
        var draft = SessionPlanDraft()
        draft.serviceID = serviceID
        draft.name = name
        draft.totalSessions = total
        draft.intervalWeeks = weeks
        draft.sessionsBefore = before
        draft.notes = notes
        return draft
    }

    @Test("A plan needs a service or a name of hers")
    func needsServiceOrName() {
        #expect(!SessionPlanRules.canSave(draft()))
        #expect(!SessionPlanRules.canSave(draft(name: "   ")))
        #expect(SessionPlanRules.canSave(draft(name: "Legs")))
        #expect(SessionPlanRules.canSave(draft(serviceID: laser.id)))
    }

    @Test("Sizes out of range, a name or notes too long, or every session done before cannot be saved")
    func limits() {
        let id = laser.id
        #expect(!SessionPlanRules.canSave(draft(serviceID: id, total: 1)))
        // The plan takes every package size (D184): up to 50 sessions, up to 52 weeks apart.
        #expect(SessionPlanRules.canSave(draft(serviceID: id, total: 50)))
        #expect(!SessionPlanRules.canSave(draft(serviceID: id, total: 51)))
        #expect(!SessionPlanRules.canSave(draft(serviceID: id, weeks: 0)))
        #expect(!SessionPlanRules.canSave(draft(serviceID: id, weeks: 53)))
        #expect(!SessionPlanRules.canSave(draft(serviceID: id, total: 4, before: 4)))
        #expect(!SessionPlanRules.canSave(draft(name: String(repeating: "a", count: 61))))
        #expect(!SessionPlanRules.canSave(draft(serviceID: id, notes: String(repeating: "a", count: 1_001))))
        #expect(SessionPlanRules.canSave(draft(serviceID: id, total: 4, before: 3)))
    }

    @Test("At least one session is always left to do")
    func beforeRange() {
        #expect(SessionPlanRules.beforeRange(totalSessions: 6) == 0...5)
        #expect(SessionPlanRules.beforeRange(totalSessions: 0) == 0...0)
    }

    @Test("A new plan starts now, copies the service's name and stores trimmed text, empty as nil")
    func newPlan() {
        let id = UUID()
        let plan = SessionPlanRules.plan(
            from: draft(serviceID: laser.id, name: "  ", total: 8, weeks: 3, before: 0, notes: " "),
            clientID: clientID, existing: nil, services: [laser], now: TestClock.now, id: id
        )

        #expect(plan.id == id && plan.clientID == clientID)
        #expect(plan.startDate == TestClock.now)
        #expect(plan.serviceID == laser.id && plan.serviceName == "Laser")
        #expect(plan.name.isEmpty && plan.title == "Laser")
        #expect(plan.totalSessions == 8 && plan.intervalWeeks == 3)
        #expect(plan.sessionsBefore == nil && plan.notes == nil)
    }

    @Test("Editing keeps the start and the copied service name, even after the service was renamed")
    func editKeepsCopiedName() {
        let stored = SessionPlan(
            clientID: clientID, name: "", serviceID: laser.id, serviceName: "Laser", totalSessions: 6,
            intervalWeeks: 4, startDate: TestClock.days(-30), remindToRebook: true
        )
        var renamed = laser
        renamed.name = "Laser hair removal"

        let plan = SessionPlanRules.plan(
            from: draft(serviceID: laser.id, name: "Legs", before: 2, notes: " Spring "), clientID: clientID,
            existing: stored, services: [renamed], now: TestClock.now
        )

        #expect(plan.id == stored.id && plan.startDate == stored.startDate)
        #expect(plan.serviceName == "Laser")
        #expect(plan.title == "Legs" && plan.sessionsBefore == 2 && plan.notes == "Spring")
    }

    @Test("Choosing another service copies that service's name")
    func changedService() {
        let peel = makeService(name: "Peel")
        let stored = SessionPlan(
            clientID: clientID, name: "", serviceID: laser.id, serviceName: "Laser", totalSessions: 6,
            intervalWeeks: 4, startDate: TestClock.days(-30), remindToRebook: true
        )

        let plan = SessionPlanRules.plan(
            from: draft(serviceID: peel.id), clientID: clientID, existing: stored, services: [laser, peel],
            now: TestClock.now
        )

        #expect(plan.serviceName == "Peel")
    }

    @Test("Ending a plan says how and when; resuming takes both away")
    func endAndResume() {
        let stored = SessionPlan(
            clientID: clientID, name: "Legs", totalSessions: 6, intervalWeeks: 4, startDate: TestClock.days(-30),
            remindToRebook: true
        )

        let ended = SessionPlanRules.ended(stored, as: .stopped, now: TestClock.now)
        #expect(ended.ending == .stopped && ended.endedAt == TestClock.now && ended.isEnded)

        let resumed = SessionPlanRules.resumed(ended)
        #expect(resumed.ending == nil && resumed.endedAt == nil && !resumed.isEnded)
    }
}
