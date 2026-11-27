//
//  ClientDeletionNotice.swift
//  BelloHub
//

import Foundation

/// What "Delete data" says about the client's appointments still to come (CLI-12): deleting her data removes them too,
/// here and on the booking server, and nobody tells the client. So the confirmation names how many there are and the
/// next one, and points to cancelling them first, which does tell her. Pure.
enum ClientDeletionNotice {
    /// The appointments that still hold a time from `now` on, soonest first.
    static func upcoming(_ appointments: [Appointment], now: Date) -> [Appointment] {
        appointments.filter { $0.status.holdsTime && $0.startsAt >= now }.sorted { $0.startsAt < $1.startsAt }
    }
}
