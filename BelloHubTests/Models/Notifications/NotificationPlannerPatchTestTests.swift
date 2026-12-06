//
//  NotificationPlannerPatchTestTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D188 H2.6: a patch test seen later reminds her once, when its watch time ends.
@Suite("NotificationPlanner patch tests")
struct NotificationPlannerPatchTestTests {
    private let calendar = TestClock.calendar()
    private let texts = NotificationTexts.localized(in: Locale(identifier: "en"))

    private func prefs() -> NotificationPrefs {
        var value = NotificationPrefs.standard
        value.quietHours = nil
        return value
    }

    @Test("A patch test seen later rings once at the end of its watch time, with generic words and no client name")
    func patchTestCheck() {
        let waiting = PatchTest(
            id: UUID(), clientID: UUID(), testedAt: TestClock.now, observedHours: 48, product: "Tint", area: nil,
            result: nil, notes: nil
        )
        let read = PatchTest(
            id: UUID(), clientID: UUID(), testedAt: TestClock.now, observedHours: 24, product: "Tint", area: nil,
            result: .noReaction, notes: nil
        )
        var input = NotificationPlanner.Input(
            now: TestClock.now, calendar: calendar, appointments: [], clients: [], prefs: prefs()
        )
        input.waitingPatchTests = [waiting, read]
        let planned = NotificationPlanner.plan(input, texts: texts).filter { $0.kind == .patchTestCheck }
        #expect(planned.count == 1)
        #expect(planned.first?.fireDate == waiting.checkAt)
        #expect(planned.first?.targetID == waiting.clientID.uuidString)
        #expect(planned.first?.body.contains("Tint") == false)
    }
}
