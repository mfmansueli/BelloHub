//
//  ServerNotificationPrefsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// SET-02: what the server's pushes follow is read from her choices, with her iPhone's time zone.
@Suite("ServerNotificationPrefs")
struct ServerNotificationPrefsTests {
    @Test("Carries the two booking switches, the quiet hours and the time zone")
    func fromPrefs() throws {
        var prefs = NotificationPrefs.standard
        prefs.newBookings = false
        prefs.clientCheckIns = false
        prefs.quietHours = QuietHoursWindow(fromMinutes: 1_320, untilMinutes: 420)
        let zone = try #require(TimeZone(identifier: "Europe/Lisbon"))

        let server = ServerNotificationPrefs(prefs: prefs, timeZone: zone)

        #expect(server == ServerNotificationPrefs(
            newBookings: false, cancellations: true, clientCheckIns: false,
            quietHours: QuietHoursWindow(fromMinutes: 1_320, untilMinutes: 420), timeZoneID: "Europe/Lisbon"
        ))
    }

    @Test("An empty quiet-hours window is not sent")
    func emptyWindow() throws {
        var prefs = NotificationPrefs.standard
        prefs.quietHours = QuietHoursWindow(fromMinutes: 600, untilMinutes: 600)
        let zone = try #require(TimeZone(identifier: "Europe/Lisbon"))

        #expect(ServerNotificationPrefs(prefs: prefs, timeZone: zone).quietHours == nil)
    }
}
