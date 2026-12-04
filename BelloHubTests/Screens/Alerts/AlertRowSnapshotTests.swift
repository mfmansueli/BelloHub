//
//  AlertRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The rows of Alerts (`AlertRow` in an `AlertListCard`) in every snapshot cell (`ComponentSnapshot`): a row that is
/// the button (a booking request with a long name, the longest weekday and date of each locale, "Not verified" and the
/// answer-by line) and one that keeps its buttons under the words, with "See all" at the end.
@MainActor
@Suite("AlertRow snapshots")
struct AlertRowSnapshotTests {
    @Test("Every row of Alerts fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("AlertRow")
            .state("new client, short") { context in
                AlertListCard(items: [makeIncomingBooking()]) { booking in
                    BookingRequestAlertRow(booking: booking, formatters: context.formatters)
                }
            }
            .state("long name, not verified, answer by, then a suggestion") { context in
                ListCard(dividerInset: 72) {
                    BookingRequestAlertRow(booking: Self.longRequest(), formatters: context.formatters)
                    SuggestionAlertRow(
                        suggestion: .init(
                            id: "s1", clientName: "Maria Fernanda Albuquerque Vasconcelos",
                            startsAt: TestClock.now.addingTimeInterval(86_400),
                            expiresAt: TestClock.now.addingTimeInterval(3600)
                        ),
                        formatters: context.formatters
                    )
                }
            }
            .state("a change with its buttons, capped") { context in
                BookingActivitySection(
                    activity: Self.activity, formatters: context.formatters, hasWaitlist: true, onSeen: { _ in },
                    onAllSeen: {}, onMessage: { _ in }
                )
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

    private static var activity: BookingActivity {
        let kinds: [BookingActivity.Kind] = [.late, .cancelled, .moved, .booked]
        return BookingActivity(
            items: kinds.enumerated().map { index, kind in
                .init(
                    id: "a\(index)", kind: kind, clientName: "Beatriz", startsAt: TestClock.now,
                    visitID: kind == .booked ? nil : UUID()
                )
            },
            moreCount: 0
        )
    }
}
