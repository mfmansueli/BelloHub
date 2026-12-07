//
//  ServedPageRuleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServedPageRule")
struct ServedPageRuleTests {
    private func page(accepting: Bool, until: Date? = nil) -> ServedPage {
        ServedPage(
            slug: "maria", inboxKey: nil, acceptingBookings: accepting, pausedUntil: until, updatedAt: TestClock.now
        )
    }

    @Test("The server's address wins unless she saved a new one on this device")
    func address() {
        #expect(ServedPageRule.address(account: "maria", local: "maria", chosenHere: nil) == .keep)
        let stale = ServedPageRule.address(account: "mariabonita", local: "teste", chosenHere: nil)
        #expect(stale == .adopt("mariabonita"))
        let chosen = ServedPageRule.address(account: "maria", local: "maria-new", chosenHere: "maria-new")
        #expect(chosen == .claim("maria-new"))
        #expect(ServedPageRule.address(account: "maria", local: "teste", chosenHere: "other") == .adopt("maria"))
        #expect(ServedPageRule.address(account: "maria", local: nil, chosenHere: nil) == .adopt("maria"))
        #expect(ServedPageRule.address(account: nil, local: "maria", chosenHere: nil) == .claim("maria"))
        #expect(ServedPageRule.address(account: "", local: nil, chosenHere: nil) == .keep)
    }

    @Test("Another device published after this one, or this one never did")
    func newerElsewhere() {
        let now = TestClock.now
        #expect(ServedPageRule.isNewerElsewhere(servedAt: now, publishedHere: nil))
        #expect(ServedPageRule.isNewerElsewhere(servedAt: now, publishedHere: now.addingTimeInterval(-1)))
        #expect(!ServedPageRule.isNewerElsewhere(servedAt: now, publishedHere: now))
        #expect(!ServedPageRule.isNewerElsewhere(servedAt: nil, publishedHere: nil))
    }

    @Test("A newer page decides what this device shows; an older one leaves this device's state")
    func follow() {
        let until = TestClock.now.addingTimeInterval(3_600)
        #expect(ServedPageRule.follow(nil, newerElsewhere: true, localAccepting: true) == .keepLocal)
        #expect(ServedPageRule.follow(page(accepting: true), newerElsewhere: false, localAccepting: true) == .keepLocal)
        #expect(ServedPageRule.follow(page(accepting: true), newerElsewhere: true, localAccepting: false) == .online)
        #expect(
            ServedPageRule.follow(page(accepting: false, until: until), newerElsewhere: true, localAccepting: true)
                == .paused(until: until)
        )
        let herPause = ServedPageRule.follow(page(accepting: false), newerElsewhere: true, localAccepting: false)
        #expect(herPause == .paused(until: nil))
        #expect(ServedPageRule.follow(page(accepting: false), newerElsewhere: true, localAccepting: true) == .stopped)
    }
}
