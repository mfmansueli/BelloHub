//
//  BookingSyncService+OnlineBooking.swift
//  BelloHub
//

import Foundation

/// Her "Stop online booking" and "Allow online booking again" for one client reach the server through the outbound
/// queue (idempotent, retried when the network is back, kept across relaunches), and the screens can tell whether
/// they are waiting or failed (CLIENTS-HEALTH-02, CALENDAR-APPOINTMENTS-06, BUSINESS-SETUP-15).
extension BookingSyncService: OnlineBookingSwitching {
    func setOnlineBookingStopped(phone: String, stopped: Bool) {
        onlineBookingFailures.remove(phone)
        queue.enqueue(.setOnlineBookingStopped(phone: phone, stopped: stopped))
    }

    func allowOnlineBookingAgain(phone: String) {
        onlineBookingFailures.remove(phone)
        queue.enqueue(.resetNoShowCount(phone: phone))
        queue.enqueue(.setOnlineBookingStopped(phone: phone, stopped: false))
    }

    /// Her count starts from zero and online booking opens again for her (2.10).
    func resetNoShowCount(phone: String) {
        queue.enqueue(.resetNoShowCount(phone: phone))
    }

    func onlineBookingState(phone: String?) -> OnlineBookingSendState {
        guard let phone, !phone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return .noPhone }
        if onlineBookingFailures.contains(phone) { return .failed }
        let waiting = queue.pending.contains { action in
            switch action.kind {
            case .setOnlineBookingStopped(let queued, _), .resetNoShowCount(let queued): queued == phone
            default: false
            }
        }
        return waiting ? .waiting : .sent
    }

    /// The queue dropped a switch or a count reset for `phone`. Without a booking server (a build without one) there
    /// is no page to stop, so that is no failure.
    func didFailOnlineBooking(phone: String, failure: BookingRepositoryError) {
        guard failure != .notPublishedYet else { return }
        onlineBookingFailures.insert(phone)
    }
}
