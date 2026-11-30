//
//  BookingPageNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BookingPageNotices")
struct BookingPageNoticesTests {
    private func makeNotices(
        _ state: PublishState = .online, saveError: Bool = false, loadError: Bool = false
    ) -> [BookingPageNotice] {
        BookingPageNotices.ordered(state: state, hasSaveError: saveError, hasLoadError: loadError)
    }

    @Test("A calm page shows no notice")
    func nothingToSay() {
        #expect(makeNotices().isEmpty)
        #expect(makeNotices(.notOnline).isEmpty)
        #expect(makeNotices(.stopped).isEmpty)
    }

    @Test("A live page that takes no bookings comes before a change that did not save and a failed read")
    func blockedFirst() {
        let notices = makeNotices(.blocked(.needsService), saveError: true, loadError: true)
        #expect(notices == [.publishBlocked, .saveError, .loadError])
    }

    @Test("A failed first publish blocks, so it comes before the save error")
    func firstPublishFailureBlocks() {
        let notices = makeNotices(.error(.offline, wasOnline: false), saveError: true)
        #expect(notices == [.publishFailure, .saveError])
    }

    @Test("A failure the live page outlives waits behind the save and load errors")
    func liveRetryableFailureWaits() {
        let notices = makeNotices(.error(.busy, wasOnline: true), saveError: true, loadError: true)
        #expect(notices == [.saveError, .loadError, .publishFailure])
    }

    @Test("A live page refused for good still blocks")
    func liveRefusalBlocks() {
        let notices = makeNotices(.error(.rejected, wasOnline: true), saveError: true)
        #expect(notices == [.publishFailure, .saveError])
    }

    @Test("Only a retryable failure on a live page is an action line")
    func failureLevel() {
        #expect(BookingPageNotices.level(of: .offline, wasOnline: true) == .action)
        #expect(BookingPageNotices.level(of: .busy, wasOnline: true) == .action)
        #expect(BookingPageNotices.level(of: .offline, wasOnline: false) == .blocking)
        #expect(BookingPageNotices.level(of: .keyMismatch, wasOnline: true) == .blocking)
        #expect(BookingPageNotices.level(of: .addressTaken, wasOnline: true) == .blocking)
    }
}
