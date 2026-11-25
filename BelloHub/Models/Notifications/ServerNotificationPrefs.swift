//
//  ServerNotificationPrefs.swift
//  BelloHub
//

import Foundation

/// SET-02: the part of her notification choices the booking server needs (`setNotificationPrefs`, API.md 6.6), so the
/// pushes it sends follow her "New bookings" and "Cancellations" switches and her quiet hours. Nothing about a client.
/// Quiet hours are read in `timeZoneID`, her iPhone's time zone: they are her own night.
struct ServerNotificationPrefs: Hashable, Codable, Sendable {
    var newBookings: Bool
    var cancellations: Bool
    var quietHours: QuietHoursWindow?
    var timeZoneID: String

    init(newBookings: Bool, cancellations: Bool, quietHours: QuietHoursWindow?, timeZoneID: String) {
        self.newBookings = newBookings
        self.cancellations = cancellations
        self.quietHours = quietHours
        self.timeZoneID = timeZoneID
    }

    /// An empty window (from = until) holds nothing, so it is not sent.
    init(prefs: NotificationPrefs, timeZone: TimeZone) {
        let window = prefs.quietHours.flatMap { $0.fromMinutes == $0.untilMinutes ? nil : $0 }
        self.init(
            newBookings: prefs.newBookings, cancellations: prefs.cancellations, quietHours: window,
            timeZoneID: timeZone.identifier
        )
    }
}
