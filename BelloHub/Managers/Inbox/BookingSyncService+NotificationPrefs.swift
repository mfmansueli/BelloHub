//
//  BookingSyncService+NotificationPrefs.swift
//  BelloHub
//

import Foundation

/// SET-02: her notification choices reach the server through the outbound queue (kept across relaunches, retried when
/// the network is back), once per value and session; every start of the session sends them again, so a value the
/// server lost is put right at the next launch.
extension BookingSyncService: NotificationPrefsSending {
    func sendNotificationPrefs(_ prefs: ServerNotificationPrefs) {
        // Before the session starts the queue belongs to nobody, and what it loads at start would replace this action.
        guard isListening, sentNotificationPrefs != prefs else { return }
        sentNotificationPrefs = prefs
        queue.enqueue(.setNotificationPrefs(prefs))
    }

    /// The server refused them for good (or there is no server): the next change or session sends them again.
    func didFailNotificationPrefs() {
        sentNotificationPrefs = nil
    }
}
