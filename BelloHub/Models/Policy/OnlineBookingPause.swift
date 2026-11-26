//
//  OnlineBookingPause.swift
//  BelloHub
//

import Foundation

/// Why a client cannot book online right now (JOURNEY-08), from what the iPhone already knows: "Stop online booking"
/// on the client, or the no-show limit reached under "Pause online booking" (D13). "I approve each booking" does not
/// stop the page, so it is no pause. It also says what lifting it changes: "Start the count again" starts the count
/// from now and turns booking back on, as No-show history does. Pure.
enum OnlineBookingPause: Equatable, Sendable {
    /// She stopped online booking for this client.
    case stopped
    /// The client reached her no-show limit and her rule pauses online booking.
    case noShowLimit

    static func of(
        client: Client, policy: NoShowPolicy, appointments: [Appointment], now: Date, calendar: Calendar
    ) -> OnlineBookingPause? {
        if client.onlineBookingStopped { return .stopped }
        guard policy.isOn, policy.action == .pauseOnline else { return nil }
        let status = NoShowEvaluator.status(
            policy: policy, client: client, appointments: appointments, now: now, calendar: calendar
        )
        return status.limitReached ? .noShowLimit : nil
    }

    /// The client after "Start the count again": no-shows before `now` stop counting and online booking is on again.
    /// The history stays. The server learns it from `allowOnlineBookingAgain(phone:)`.
    static func lifted(_ client: Client, now: Date) -> Client {
        var updated = client
        updated.noShowCountResetAt = now
        updated.onlineBookingStopped = false
        updated.stopReason = nil
        return updated
    }
}
