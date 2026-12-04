//
//  HomeBlockIDsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The identities Home's rows animate by (`motionRows`): a confirmed, moved or cancelled visit is a different list.
@Suite("HomeBlockIDs")
struct HomeBlockIDsTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)

    private func digest(_ visits: [Appointment], clients: [Client]) -> AgendaDigest {
        AgendaDigest.make(
            AgendaDigest.Input(
                appointments: visits, clients: clients, services: [], blocks: [],
                availability: makeAvailability(), prefs: .standard, now: TestClock.now
            ),
            days: days
        )
    }

    private let nothing = HomeToSort(lines: [])

    @Test("A clear day is one block")
    func clearDay() {
        #expect(HomeBlockIDs.make(digest: digest([], clients: []), toSort: nothing) == ["empty"])
    }

    @Test("The next visit leads, then the rest of today, the lines to sort out and the offer")
    func order() {
        let ana = makeClient(name: "Ana Costa")
        let first = makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 13:00"))
        let second = makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 15:00"))

        let ids = HomeBlockIDs.make(
            digest: digest([second, first], clients: [ana]),
            toSort: HomeToSort(lines: [.reminders(count: 2), .followUps(count: 1)]), offer: .notifications
        )

        #expect(ids == [
            "next.\(first.id.uuidString)", "rest.\(second.id.uuidString)", "toSort.reminders", "toSort.followUps",
            "notifications"
        ])
    }

    @Test("The offer of her page is a notice above the day, so it is not one of the day's blocks (IN-10)")
    func pageOfferIsANotice() {
        for step in [HomePageOffer.Step.goOnline, .working, .failed] {
            let ids = HomeBlockIDs.make(digest: digest([], clients: []), toSort: nothing, offer: .page(step))
            #expect(ids == ["empty"])
        }
    }

    @Test("A cancelled visit leaves the list, so exactly that identity is removed")
    func cancelledLeaves() {
        let ana = makeClient(name: "Ana Costa")
        let first = makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 13:00"))
        let second = makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 15:00"))
        let before = HomeBlockIDs.make(digest: digest([first, second], clients: [ana]), toSort: nothing)
        var cancelled = second
        cancelled.status = .cancelled
        let after = HomeBlockIDs.make(digest: digest([first, cancelled], clients: [ana]), toSort: nothing)

        let change = MotionChange.rowChange(from: before, to: after)

        #expect(change == .init(inserted: 0, removed: 1, isReorder: false))
    }

    // MARK: - Caps (D110)

    @Test("A capped list shows its first rows and adds See all only when rows are left out")
    func capping() {
        #expect(HomeBlockIDs.shown([1, 2, 3, 4, 5], limit: 3) == [1, 2, 3])
        #expect(HomeBlockIDs.shown([1, 2], limit: 3) == [1, 2])
        #expect(!HomeBlockIDs.showsSeeAll(count: 3, limit: 3))
        #expect(HomeBlockIDs.showsSeeAll(count: 4, limit: 3))
        #expect(HomeToSort.shown == 3 && HomeBlockIDs.restShown == 3)
    }

    @Test("Three lines to sort out are on Home")
    func linesCapped() {
        let toSort = HomeToSort(lines: [
            .requests(count: 1), .waitlist(count: 2), .reminders(count: 3), .followUps(count: 1)
        ])

        let ids = HomeBlockIDs.make(digest: digest([], clients: []), toSort: toSort)

        #expect(ids == ["empty", "toSort.requests", "toSort.waitlist", "toSort.reminders"])
    }

    @Test("The rest of today lists three visits, then See all")
    func restCapped() {
        let ana = makeClient(name: "Ana Costa")
        let hours = ["13:00", "14:00", "15:00", "16:00", "17:00"]
        let visits = hours.map { makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 \($0)")) }

        let ids = HomeBlockIDs.make(digest: digest(visits, clients: [ana]), toSort: nothing)

        let rest = ids.filter { $0.hasPrefix("rest.") }
        #expect(rest.count == HomeBlockIDs.restShown + 1)
        #expect(rest.last == "rest.seeAll")
        #expect(rest.dropLast() == visits.dropFirst().prefix(3).map { "rest.\($0.id.uuidString)" })
    }
}
