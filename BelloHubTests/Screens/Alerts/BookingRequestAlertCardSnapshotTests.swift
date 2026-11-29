//
//  BookingRequestAlertCardSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The booking request row of Alerts (`BookingRequestAlertCard` on the shared `AlertCard`) in every snapshot cell
/// (`ComponentSnapshot`): a long name, the longest weekday and date of each locale, "Not verified" and the answer-by
/// line. Its Review link draws as it does on Alerts; the harness draws no navigation stack (UIKit, which
/// `ImageRenderer` leaves blank).
@MainActor
@Suite("BookingRequestAlertCard snapshots")
struct BookingRequestAlertCardSnapshotTests {
    @Test("Every booking request row fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("BookingRequestAlertCard")
            .state("new client, short") { context in
                BookingRequestAlertCard(booking: makeIncomingBooking(), formatters: context.formatters)
            }
            .state("long name, not verified, answer by") { context in
                BookingRequestAlertCard(booking: Self.longRequest(), formatters: context.formatters)
            }
            .sweep()
    }

    private static func longRequest() -> IncomingBooking {
        var booking = makeIncomingBooking(
            reason: .noShowLimit, daysAhead: 3, clientName: "Maria Fernanda Albuquerque Vasconcelos"
        )
        booking.verification = "whatsapp"
        booking.reference = "K7Q2M"
        booking.pendingExpiresAt = booking.startsAt.addingTimeInterval(-86_400)
        return booking
    }
}
