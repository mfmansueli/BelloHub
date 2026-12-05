//
//  VisitSavedPillTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitSavedPill")
struct VisitSavedPillTests {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private func makePill(savedAt: Date? = nil, hidesIn seconds: TimeInterval = 2) -> VisitSavedPill {
        VisitSavedPill(savedAt: savedAt ?? now, hidesAt: now.addingTimeInterval(seconds))
    }

    @Test("A save that worked shows the pill for two seconds, then it is gone")
    func savedShowsForTwoSeconds() throws {
        let pill = try #require(VisitSavedPill.next(after: .saved(now), current: nil, now: now))
        #expect(pill.savedAt == now)
        #expect(pill.isVisible(at: now))
        #expect(pill.isVisible(at: now.addingTimeInterval(1.9)))
        #expect(!pill.isVisible(at: now.addingTimeInterval(2)))
        #expect(pill.remaining(at: now.addingTimeInterval(0.5)) == 1.5)
        #expect(pill.remaining(at: now.addingTimeInterval(5)) == 0)
    }

    @Test("A new save starts the two seconds again and tells the new time")
    func newSaveRestarts() throws {
        let later = now.addingTimeInterval(1.5)
        let pill = try #require(VisitSavedPill.next(after: .saved(later), current: makePill(), now: later))
        #expect(pill.savedAt == later)
        #expect(pill.isVisible(at: now.addingTimeInterval(3)))
    }

    @Test("A save still running keeps the pill on screen, and brings none back once it is gone")
    func savingKeepsTheCurrentOne() {
        let current = makePill()
        #expect(VisitSavedPill.next(after: .saving, current: current, now: now.addingTimeInterval(1)) == current)
        #expect(VisitSavedPill.next(after: .saving, current: current, now: now.addingTimeInterval(3)) == nil)
        #expect(VisitSavedPill.next(after: .saving, current: nil, now: now) == nil)
    }

    @Test("A failed save or nothing to save takes the pill away at once")
    func failedAndIdleHideIt() {
        #expect(VisitSavedPill.next(after: .failed, current: makePill(), now: now) == nil)
        #expect(VisitSavedPill.next(after: .idle, current: makePill(), now: now) == nil)
    }

    @Test("Held for UI tests, the pill stays as long as a held toast")
    func heldForUITests() throws {
        let pill = try #require(VisitSavedPill.next(after: .saved(now), current: nil, now: now, holds: true))
        #expect(pill.isVisible(at: now.addingTimeInterval(ToastTiming.uiTestHold - 1)))
    }
}
