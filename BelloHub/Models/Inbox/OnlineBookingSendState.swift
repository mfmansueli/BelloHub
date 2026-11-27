//
//  OnlineBookingSendState.swift
//  BelloHub
//

import Foundation

/// Where her "Stop online booking" (or "Allow online booking again") for one client stands on the booking server, so
/// the screens can say it honestly (CLIENTS-HEALTH-02).
enum OnlineBookingSendState: Equatable, Sendable {
    /// Nothing waiting: the server has what the app has.
    case sent
    /// Waiting in the outbound queue (offline, or about to be sent).
    case waiting
    /// The server refused it for good; she can try again.
    case failed
    /// The client has no phone, and the server knows clients by phone: the switch only applies in the app.
    case noPhone

    /// What ClientEdit says under the switch: "no phone" while the form stops a client who has none; otherwise the
    /// saved switch's state when it is not on the server yet. Nil when there is nothing to say.
    static func shownOnEdit(
        draftStopped: Bool, draftPhone: String, saved: OnlineBookingSendState?
    ) -> OnlineBookingSendState? {
        if draftStopped && draftPhone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .noPhone }
        guard let saved, saved != .sent, saved != .noPhone else { return nil }
        return saved
    }
}
