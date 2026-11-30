//
//  VisitServiceLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitServiceLine")
struct VisitServiceLineTests {
    private let words = VisitServiceLine.Words(bookedFor: { "booked for \($0)" }, chooseBooking: "Choose the booking")

    @Test("When, then which booking")
    func withBooking() {
        #expect(VisitServiceLine.make(when: "Today, 16:00", bookingTime: "16:00", asksBooking: true, words: words)
            == "Today, 16:00 · booked for 16:00")
    }

    @Test("Asks for the booking only when one can still be chosen")
    func asksBooking() {
        #expect(VisitServiceLine.make(when: "Today, 16:00", bookingTime: nil, asksBooking: true, words: words)
            == "Today, 16:00 · Choose the booking")
        #expect(VisitServiceLine.make(when: "Today, 16:00", bookingTime: nil, asksBooking: false, words: words)
            == "Today, 16:00")
    }
}
