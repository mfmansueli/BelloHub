//
//  VisitServiceLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitServiceLine")
struct VisitServiceLineTests {
    private let words = VisitServiceLine.Words(bookedFor: { "booked for \($0)" }, chooseBooking: "Choose the booking")

    private func line(time: String = "16:00", booking: String?, asks: Bool = false) -> String {
        VisitServiceLine.make(day: "Today", time: time, bookingTime: booking, asksBooking: asks, words: words)
    }

    @Test("The day, then which booking; the time is written once")
    func withBooking() {
        #expect(line(booking: "16:00", asks: true) == "Today · booked for 16:00")
    }

    @Test("A visit at another time than its booking says both")
    func anotherTime() {
        #expect(line(time: "16:40", booking: "16:00") == "Today · 16:40 · booked for 16:00")
    }

    @Test("Asks for the booking only when one can still be chosen")
    func asksBooking() {
        #expect(line(booking: nil, asks: true) == "Today · 16:00 · Choose the booking")
        #expect(line(booking: nil) == "Today · 16:00")
    }
}
