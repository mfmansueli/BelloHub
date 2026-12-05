//
//  VisitServiceLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitServiceLine")
struct VisitServiceLineTests {
    private let words = VisitServiceLine.Words(
        bookedFor: { "booked for \($0)" }, chooseBooking: "Choose the booking", insteadOf: { "instead of \($0)" }
    )

    private func line(
        time: String = "16:00", booking: String?, replaced: String? = nil, asks: Bool = false
    ) -> String {
        VisitServiceLine.make(
            day: "Today", time: time, bookingTime: booking, replaced: replaced, asksBooking: asks, words: words
        )
    }

    @Test("The day, then which booking; the time is written once")
    func withBooking() {
        #expect(line(booking: "16:00", asks: true) == "Today · booked for 16:00")
    }

    @Test("A visit at another time than its booking says both")
    func anotherTime() {
        #expect(line(time: "16:40", booking: "16:00") == "Today · 16:40 · booked for 16:00")
    }

    @Test("The service the booking took the place of is said, only with a booking")
    func replaced() {
        #expect(line(booking: "16:00", replaced: "Peel") == "Today · booked for 16:00 · instead of Peel")
        #expect(line(booking: nil, replaced: "Peel") == "Today · 16:00")
    }

    private func asks(
        booking: Bool = false, chosen: String? = nil, saved: String? = nil, isLocked: Bool = false
    ) -> Bool {
        VisitServiceLine.asksService(
            hasBooking: booking, chosen: chosen, saved: saved, fallback: "Visit", isLocked: isLocked
        )
    }

    @Test("Asks which service it was while nothing says it, also on a draft saved without one")
    func asksService() {
        #expect(asks())
        #expect(asks(saved: ""))
        #expect(asks(saved: "Visit"))
    }

    @Test("Asks nothing when a booking, a choice or the saved record says it, nor on a locked record")
    func serviceIsKnown() {
        #expect(!asks(booking: true))
        #expect(!asks(chosen: "Peel"))
        #expect(!asks(saved: "A service she deleted"))
        #expect(!asks(isLocked: true))
    }

    @Test("Asks for the booking only when one can still be chosen")
    func asksBooking() {
        #expect(line(booking: nil, asks: true) == "Today · 16:00 · Choose the booking")
        #expect(line(booking: nil) == "Today · 16:00")
    }
}
