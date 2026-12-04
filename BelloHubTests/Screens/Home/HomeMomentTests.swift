//
//  HomeMomentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What Home's card and its round actions do at each moment of the day (D162).
@Suite("HomeMoment")
struct HomeMomentTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)

    private func moment(_ visits: [Appointment], clients: [Client], now: Date = TestClock.now) -> HomeMoment {
        HomeMoment(AgendaDigest.make(
            AgendaDigest.Input(
                appointments: visits, clients: clients, services: [], blocks: [],
                availability: makeAvailability(), prefs: .standard, now: now
            ),
            days: days
        ))
    }

    @Test("A clear day offers Book, in orange, and Register")
    func clearDay() {
        let moment = moment([], clients: [])

        #expect(HomeAction.shown(at: moment) == [.book, .register])
        #expect(HomePrimaryAction.at(moment) == .book)
    }

    @Test("Before today's visit Open is orange; during it, Register; the buttons never move")
    func theOrangeFollowsTheMoment() {
        let ana = makeClient(name: "Ana Costa")
        let visit = makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 13:00"))
        let before = moment([visit], clients: [ana], now: TestClock.date("2026-10-01 12:00"))
        let during = moment([visit], clients: [ana], now: TestClock.date("2026-10-01 13:10"))

        #expect(HomeAction.shown(at: before) == [.open, .book, .register, .late])
        #expect(HomeAction.shown(at: during) == HomeAction.shown(at: before))
        #expect(HomePrimaryAction.at(before) == .open)
        #expect(HomePrimaryAction.at(during) == .register)
    }

    @Test("With the next visit on another day there is no Late, and Book is orange")
    func anotherDay() {
        let ana = makeClient(name: "Ana Costa")
        let moment = moment(
            [makeVisit(clientID: ana.id, start: TestClock.date("2026-10-02 10:00"))], clients: [ana]
        )

        #expect(HomeAction.shown(at: moment) == [.open, .book, .register])
        #expect(HomePrimaryAction.at(moment) == .book)
    }

    @Test("A visit whose client is gone has nobody to tell")
    func noClientNoLate() {
        let moment = moment([makeVisit(clientID: UUID(), start: TestClock.date("2026-10-01 13:00"))], clients: [])

        #expect(!HomeAction.shown(at: moment).contains(.late))
    }

    @Test("Last time is on the card before the visit, hours ahead too, and leaves once the visit starts")
    func lastTime() {
        let ana = makeClient(name: "Ana Costa")
        let visit = makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 13:00"))
        func shows(_ time: String) -> Bool {
            moment([visit], clients: [ana], now: TestClock.date("2026-10-01 \(time)")).showsLastTime
        }

        #expect(shows("09:00"))
        #expect(shows("12:59"))
        #expect(!shows("13:00"))
        #expect(!HomeMoment().showsLastTime, "with no visit there is no card")
    }
}
