//
//  OutdatedVisitAlertRemover.swift
//  BelloHub
//

import UserNotifications

/// JOURNEY-03: removes the pending "about to start" alert of a booking the client moved or canceled, from
/// `AppDelegate` as the push arrives, so it works while the app is closed or locked (nothing else runs then: the
/// vault, the plan and Apple Calendar wait for her to unlock). The next plan, once the app syncs, adds the alert for
/// a moved visit at its new time.
struct OutdatedVisitAlertRemover {
    func remove(for event: PushEvent) async {
        guard let bookingID = event.outdatedVisitAlertBookingID else { return }
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map { request in
            OutdatedVisitAlerts.Pending(
                identifier: request.identifier,
                bookingID: request.content.userInfo[PlannedNotification.bookingIDKey] as? String
            )
        }
        let outdated = OutdatedVisitAlerts.identifiers(bookingID: bookingID, pending: pending)
        guard !outdated.isEmpty else { return }
        center.removePendingNotificationRequests(withIdentifiers: outdated)
    }
}
