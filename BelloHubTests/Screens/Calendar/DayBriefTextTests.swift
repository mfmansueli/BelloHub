//
//  DayBriefTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DayBriefText")
struct DayBriefTextTests {
    private let formatters = Formatters(
        locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "BRL", firstWeekday: 2
    )

    private var text: DayBriefText { DayBriefText(formatters: formatters) }

    private func time(_ value: String) -> String {
        formatters.time(friday(value))
    }

    private func span(_ start: String, _ end: String) -> DateInterval {
        DateInterval(start: friday(start), end: friday(end))
    }

    @Test("Today's line: the clients today, then the free stretch")
    func todayLine() {
        let brief = DayBrief(clients: 4, isToday: true, free: .stretches([span("16:00", "18:00")]))
        #expect(text.line(brief) == "4 clients today · free \(time("16:00"))–\(time("18:00"))")
    }

    @Test("A stretch of time on the line never breaks at its dash")
    func unbroken() {
        #expect(DayBriefText.unbroken("free 9:00–11:00 and 12:00–18:00")
            == "free 9:00\u{2060}–\u{2060}11:00 and 12:00\u{2060}–\u{2060}18:00")
        #expect(DayBriefText.unbroken("Nothing booked yet") == "Nothing booked yet")
    }

    @Test("Two stretches are both said; three or more are counted with the first start")
    func stretches() {
        let two = DayBrief(
            clients: 1, isToday: false, free: .stretches([span("09:00", "10:00"), span("16:00", "18:00")])
        )
        #expect(text.line(two)
            == "1 client · free \(time("09:00"))–\(time("10:00")) and \(time("16:00"))–\(time("18:00"))")
        let many = DayBrief(clients: 2, isToday: false, free: .many(count: 3, firstStart: friday("09:00")))
        #expect(text.line(many) == "2 clients · 3 free slots, first at \(time("09:00"))")
    }

    @Test("Empty, full, past and day-off days each have their own words")
    func states() {
        #expect(text.line(DayBrief(clients: 0, isToday: false, free: .allDay)) == "Nothing booked yet · free all day")
        #expect(text.line(DayBrief(clients: 6, isToday: false, free: .full)) == "6 clients · fully booked")
        #expect(text.line(DayBrief(clients: 0, isToday: false, free: .full)) == "Nothing booked yet")
        #expect(text.line(DayBrief(clients: 0, isToday: false, free: .over)) == "No visits")
        #expect(text.line(DayBrief(clients: 3, isToday: false, free: .over)) == "3 clients")
        #expect(text.line(DayBrief(clients: 0, isToday: false, free: .dayOff)) == "Day off")
        #expect(text.line(DayBrief(clients: 1, isToday: false, free: .dayOff)) == "1 client · day off")
    }

    @Test("The count uses her own word for the people she serves")
    func clientTerm() {
        let patients = DayBriefText(formatters: formatters, term: .patient)
        #expect(patients.line(DayBrief(clients: 3, isToday: true, free: .full)) == "3 patients today · fully booked")
        #expect(patients.line(DayBrief(clients: 1, isToday: false, free: .over)) == "1 patient")
    }

    @Test("VoiceOver hears the line with a pause instead of the dot")
    func spoken() {
        let brief = DayBrief(clients: 4, isToday: true, free: .allDay)
        #expect(text.spoken(brief) == "4 clients today, free all day")
    }

    @Test("A day of the strip says its clients and how full it is")
    func occupancy() {
        let brief = DayBrief(clients: 24, isToday: false, free: .stretches([span("16:00", "18:00")]))
        let almost = DayOccupancy.Reading(level: .full, noRoom: false)
        #expect(text.occupancy(brief, reading: almost) == "24 clients, almost full")
        #expect(text.occupancy(brief, reading: DayOccupancy.Reading(level: .half, noRoom: false))
            == "24 clients, about half full")
        #expect(text.occupancy(brief, reading: DayOccupancy.Reading(level: .low, noRoom: false))
            == "24 clients, mostly free")
        #expect(text.occupancy(brief, reading: DayOccupancy.Reading(level: .full, noRoom: true))
            == "24 clients, fully booked")
        #expect(text.occupancy(DayBrief(clients: 0, isToday: false, free: .dayOff), reading: nil) == "Day off")
        #expect(text.occupancy(DayBrief(clients: 2, isToday: false, free: .over), reading: almost) == "2 clients")
    }

    @Test("A week heading says the date, then the day's line")
    func heading() {
        let brief = DayBrief(clients: 1, isToday: false, free: .full)
        #expect(text.heading(friday("00:00"), brief: brief) == "Friday, October 2, 1 client, fully booked")
    }

    @Test("In Arabic the spoken line carries no isolate marks")
    func arabicSpoken() {
        let arabic = DayBriefText(formatters: Formatters(
            locale: Locale(identifier: "ar"), timeZone: TestClock.saoPaulo, currencyCode: "BRL", firstWeekday: 2
        ))
        let spoken = arabic.spoken(DayBrief(clients: 4, isToday: true, free: .stretches([span("16:00", "18:00")])))
        #expect(!spoken.unicodeScalars.contains { (0x2066...0x2069).contains($0.value) }, "\(spoken)")
    }
}
