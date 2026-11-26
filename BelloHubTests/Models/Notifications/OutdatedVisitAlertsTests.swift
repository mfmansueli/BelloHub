//
//  OutdatedVisitAlertsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-03: a booking push for a moved or cancelled visit finds that visit's pending about-to-start alert by its
/// booking id, and only that one, even while the vault is locked.
@Suite("OutdatedVisitAlerts")
struct OutdatedVisitAlertsTests {
    @Test("An online booking's next-visit alert carries its booking id, and only its own alert matches")
    func nextVisitCarriesTheBooking() throws {
        var visit = makeVisit(start: TestClock.date("2026-10-01 15:00"))
        visit.bookingID = "bk-7"
        let planned = NotificationPlanner.plan(
            NotificationPlanner.Input(
                now: TestClock.now, calendar: TestClock.calendar(), appointments: [visit], clients: [],
                prefs: .standard
            ),
            texts: NotificationTexts.localized(in: Locale(identifier: "en"))
        )
        let notification = try #require(planned.first { $0.kind == .nextVisit })
        #expect(notification.userInfo[PlannedNotification.bookingIDKey] == "bk-7")

        let pending = [
            OutdatedVisitAlerts.Pending(identifier: notification.id, bookingID: "bk-7"),
            OutdatedVisitAlerts.Pending(identifier: "bello.nextVisit.other", bookingID: "bk-8"),
            OutdatedVisitAlerts.Pending(identifier: "bello.dailySummary.2026-10-01", bookingID: "bk-7"),
            OutdatedVisitAlerts.Pending(identifier: "other.app.thing", bookingID: "bk-7")
        ]
        #expect(OutdatedVisitAlerts.identifiers(bookingID: "bk-7", pending: pending) == [notification.id])
    }
}
