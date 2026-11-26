//
//  BookingAttemptAlert.swift
//  BelloHub
//

import Foundation

/// One try of a client she paused (JOURNEY-07) as Alerts shows it: who, what and when they wanted, how many times,
/// why the page said no, and her client when the phone matches one (Message and Start the count again need it). Pure.
struct BookingAttemptAlert: Identifiable, Equatable, Sendable {
    let attempt: BookingAttempt
    let clientID: UUID?

    var id: String { attempt.id }

    static func make(_ attempts: [BookingAttempt], clientIDs: [String: UUID]) -> [BookingAttemptAlert] {
        attempts.map { BookingAttemptAlert(attempt: $0, clientID: clientIDs[$0.client.phone]) }
    }
}
