//
//  AvailabilityNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AvailabilityNotices")
struct AvailabilityNoticesTests {
    private func makeNotices(
        saveError: Bool = false, loadError: Bool = false, starter: Bool = false
    ) -> [AvailabilityNotice] {
        AvailabilityNotices.ordered(hasSaveError: saveError, hasLoadError: loadError, isStarter: starter)
    }

    @Test("Her own hours, read and saved, need no notice")
    func nothingToSay() {
        #expect(makeNotices().isEmpty)
    }

    @Test("Starter hours show the explanation line")
    func starterLine() {
        #expect(makeNotices(starter: true) == [.starter])
    }

    @Test("A failed save comes before the starter line")
    func saveErrorFirst() {
        #expect(makeNotices(saveError: true, starter: true) == [.saveError, .starter])
    }

    @Test("Hours that could not be read hide the starter line, and wait behind a failed save")
    func loadErrorHidesStarter() {
        #expect(makeNotices(loadError: true, starter: true) == [.loadError])
        #expect(makeNotices(saveError: true, loadError: true, starter: true) == [.saveError, .loadError])
    }
}
