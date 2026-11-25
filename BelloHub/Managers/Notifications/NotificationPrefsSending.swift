//
//  NotificationPrefsSending.swift
//  BelloHub
//

/// Where her notification choices go so the server's pushes follow them (SET-02): `BookingSyncService` queues them
/// for the server (`setNotificationPrefs`); fakes in tests.
@MainActor
protocol NotificationPrefsSending: AnyObject {
    /// Sending the value it already sent this session does nothing.
    func sendNotificationPrefs(_ prefs: ServerNotificationPrefs)
}
