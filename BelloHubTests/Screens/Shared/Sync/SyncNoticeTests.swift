//
//  SyncNoticeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("SyncNotice")
struct SyncNoticeTests {
    @Test("All sent and the page up to date: nothing is shown")
    func quiet() {
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 0, publish: .online) == nil)
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 0, publish: .notOnline) == nil)
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 2, publish: .online) == nil, "still sending")
    }

    @Test("No connection, from the queue or the publisher, says offline")
    func offline() {
        #expect(SyncNotice.make(queueWaitingOn: .unreachable, pendingCount: 1, publish: .online) == .offline)
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 0, publish: .error(.offline, wasOnline: true))
            == .offline)
    }

    @Test("A busy server with changes in the queue says they wait")
    func waiting() {
        #expect(SyncNotice.make(queueWaitingOn: .busy, pendingCount: 1, publish: .online) == .waiting)
        #expect(SyncNotice.make(queueWaitingOn: .busy, pendingCount: 0, publish: .online) == nil)
    }

    @Test("A live page that did not take her changes is out of date; a retry in progress is not")
    func pageOutOfDate() {
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 0, publish: .error(.rejected, wasOnline: true))
            == .pageOutOfDate)
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 0, publish: .blocked(.needsService))
            == .pageOutOfDate)
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 0, publish: .error(.busy, wasOnline: true)) == nil)
        #expect(SyncNotice.make(queueWaitingOn: nil, pendingCount: 0, publish: .error(.rejected, wasOnline: false))
            == nil, "a page that never went online has its own screen")
    }

    @Test("Offline and waiting are status lines; the page out of date asks her to look (D125)")
    func levels() {
        #expect(SyncNotice.offline.level == .status)
        #expect(SyncNotice.waiting.level == .status)
        #expect(SyncNotice.pageOutOfDate.level == .action)
    }
}
