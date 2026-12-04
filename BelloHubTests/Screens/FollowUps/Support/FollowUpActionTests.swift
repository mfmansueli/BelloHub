//
//  FollowUpActionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// One button and the ⋯ menu beside it on every row of "To reach out" (canvas inicio-2026-12): what goes in the menu.
@Suite("FollowUpAction")
struct FollowUpActionTests {
    private func makeItem(_ kind: FollowUpKind, reason: FollowUpReason, appointmentID: UUID? = nil) -> FollowUpItem {
        var item = FollowUpItem(
            kind: kind, clientID: UUID(), occurrence: "\(kind.rawValue):\(UUID())", due: TestClock.now, reason: reason
        )
        item.appointmentID = appointmentID
        return item
    }

    @Test("A reminder never opened yet still has its menu, with Open appointment")
    func reminderMenu() {
        let visit = UUID()
        let item = makeItem(
            .reminder, reason: .reminder(visitStart: TestClock.now, serviceName: "Peeling"), appointmentID: visit
        )

        #expect(FollowUpAction.hasMenu(item))
        #expect(FollowUpAction.openableVisit(item) == visit)
        #expect(!FollowUpAction.offersMarkSent(item))
    }

    @Test("Not back keeps Book, now in the menu beside Message")
    func notBackMenu() {
        let item = makeItem(.notBack, reason: .notBack(daysSinceLastVisit: 90))

        #expect(FollowUpAction.hasMenu(item))
        #expect(FollowUpAction.offersBooking(item))
        #expect(FollowUpAction.openableVisit(item) == nil)
    }

    @Test("A reaction note has nothing besides its button, so no menu")
    func reactionHasNoMenu() {
        let item = makeItem(.reactionFollowUp, reason: .reactionFollowUp(occurredAt: TestClock.now))

        #expect(!FollowUpAction.hasMenu(item))
    }

    @Test("Birthdays and check-ins keep Later and Dismiss in the menu")
    func setAsideMenus() {
        let birthday = makeItem(.birthday, reason: .birthday(date: TestClock.now, isToday: false))
        let checkIn = makeItem(.postVisit, reason: .postVisit(visitStart: TestClock.now, serviceName: "Peeling"))

        #expect(FollowUpAction.hasMenu(birthday) && FollowUpAction.hasMenu(checkIn))
    }
}
