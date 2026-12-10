//
//  CalendarMirrorChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CalendarMirrorChoice")
struct CalendarMirrorChoiceTests {
    private let first = TestClock.date("2026-10-02 10:00")

    @Test("One calendar is kept as it is")
    func one() {
        let choice = CalendarMirrorChoice.choose([.init(identifier: "a", oldestEvent: nil)])
        #expect(choice.keep == "a" && choice.remove.isEmpty)
    }

    @Test("Two devices' calendars: the one holding the oldest event stays on both, whatever their identifiers")
    func oldestWins() {
        let mine = CalendarMirrorChoice.Candidate(
            identifier: "a-this-device", oldestEvent: first.addingTimeInterval(90)
        )
        let theirs = CalendarMirrorChoice.Candidate(identifier: "z-other-device", oldestEvent: first)
        let here = CalendarMirrorChoice.choose([mine, theirs])
        let there = CalendarMirrorChoice.choose([theirs, mine])
        #expect(here.keep == "z-other-device" && here.remove == ["a-this-device"])
        #expect(there.keep == here.keep, "both devices settle on the same calendar")
    }

    @Test("An empty calendar gives way to one with events")
    func emptyGivesWay() {
        let choice = CalendarMirrorChoice.choose([
            .init(identifier: "a", oldestEvent: nil), .init(identifier: "b", oldestEvent: first)
        ])
        #expect(choice.keep == "b" && choice.remove == ["a"])
    }

    @Test("No calendar, nothing to keep or remove")
    func none() {
        let choice = CalendarMirrorChoice.choose([])
        #expect(choice.keep == nil && choice.remove.isEmpty)
    }
}
