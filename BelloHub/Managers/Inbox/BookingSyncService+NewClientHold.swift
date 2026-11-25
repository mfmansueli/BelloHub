//
//  BookingSyncService+NewClientHold.swift
//  BelloHub
//

import Foundation

/// D61: the iPhone decides the free registrations (D59) and the booking server follows. The flag goes through the
/// outbound queue (kept across relaunches, retried when the network is back, sent in order with the earlier ones), so
/// the last value she reached is the one the server keeps. It is queued once per value and session: every start of the
/// session sends it again, so a value the server lost or refused is put right at the next launch.
extension BookingSyncService: NewClientHoldSending {
    func sendNewClientHold(_ hold: Bool) {
        // Before the session starts the queue belongs to nobody, and what it loads at start would replace this action.
        guard isListening, sentNewClientHold != hold else { return }
        sentNewClientHold = hold
        queue.enqueue(.setHoldNewClients(hold: hold))
    }

    /// The server refused it for good (or there is no server): the next count refresh sends it again. Not
    /// `lastFailure`, which is the request screens' error line.
    func didFailNewClientHold() {
        sentNewClientHold = nil
    }
}
