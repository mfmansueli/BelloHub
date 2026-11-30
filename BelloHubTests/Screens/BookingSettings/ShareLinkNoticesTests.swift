//
//  ShareLinkNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ShareLinkNotices")
struct ShareLinkNoticesTests {
    private func makeFirst(_ state: PublishState) -> ShareLinkNotice? {
        ShareLinkNotices.ordered(state: state).first
    }

    @Test("With nothing wrong the status line shows")
    func statusLine() {
        #expect(makeFirst(.online) == .status)
        #expect(makeFirst(.notOnline) == .status)
        #expect(makeFirst(.stopped) == .status)
        #expect(makeFirst(.paused(until: nil)) == .status)
    }

    @Test("A page that takes no bookings comes before the status line")
    func blockedBeforeStatus() {
        #expect(ShareLinkNotices.ordered(state: .blocked(.needsService)) == [.publishBlocked, .status])
    }

    @Test("A failed publish comes before the status line, whether it blocks or only waits")
    func failureBeforeStatus() {
        #expect(makeFirst(.error(.offline, wasOnline: false)) == .publishFailure)
        #expect(makeFirst(.error(.offline, wasOnline: true)) == .publishFailure)
    }
}
