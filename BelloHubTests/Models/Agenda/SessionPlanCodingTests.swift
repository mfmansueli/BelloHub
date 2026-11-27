//
//  SessionPlanCodingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// How a treatment plan is stored (D62-9): older plans still read, her name and notes for it are sealed.
@Suite("SessionPlan coding")
struct SessionPlanCodingTests {
    private func plan(name: String = "Legs", notes: String? = "Spring") -> SessionPlan {
        SessionPlan(
            clientID: UUID(), name: name, serviceID: UUID(), serviceName: "Laser", totalSessions: 6,
            intervalWeeks: 4, startDate: TestClock.now, remindToRebook: true, sessionsBefore: 1, notes: notes
        )
    }

    @Test("A plan stored before plans had a service, notes or an ending reads with none of them")
    func olderPlanReads() throws {
        let object: [String: Any] = [
            "id": UUID().uuidString, "clientID": UUID().uuidString, "name": "Skin barrier repair",
            "totalSessions": 6, "intervalWeeks": 4, "startDate": TestClock.now.timeIntervalSinceReferenceDate,
            "remindToRebook": true
        ]
        let plan = try JSONDecoder().decode(SessionPlan.self, from: JSONSerialization.data(withJSONObject: object))

        #expect(plan.title == "Skin barrier repair")
        #expect(plan.serviceID == nil && plan.serviceName == nil && plan.sessionsBefore == nil)
        #expect(plan.notes == nil && plan.ending == nil && plan.endedAt == nil && !plan.isEnded)
    }

    @Test("An ending written by a newer version reads as stopped")
    func unknownEnding() throws {
        var object = try #require(
            try JSONSerialization.jsonObject(with: JSONEncoder().encode(plan())) as? [String: Any]
        )
        object["ending"] = "paused"
        let plan = try JSONDecoder().decode(SessionPlan.self, from: JSONSerialization.data(withJSONObject: object))

        #expect(plan.ending == .stopped)
    }

    @Test("With no name of hers the plan is called by its service")
    func title() {
        #expect(plan(name: "  ").title == "Laser")
        #expect(plan().title == "Legs")
    }

    @Test("Her name for the plan and her notes are sealed; the rhythm stays in the clear for the reminders")
    func sealedKeys() throws {
        #expect(SessionPlan.sensitiveKeys == ["name", "notes"])
        let split = try VaultCoding.split(plan())
        let clear = try #require(try JSONSerialization.jsonObject(with: split.plain) as? [String: Any])

        #expect(clear["name"] == nil && clear["notes"] == nil)
        #expect(clear["totalSessions"] as? Int == 6 && clear["intervalWeeks"] as? Int == 4)
        #expect(split.sensitive != nil)
    }
}
