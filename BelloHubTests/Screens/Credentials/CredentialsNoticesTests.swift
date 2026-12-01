//
//  CredentialsNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CredentialsNotices")
struct CredentialsNoticesTests {
    private func makeNotices(
        saveError: Bool = false, loadError: Bool = false, overLimit: Bool = false
    ) -> [CredentialsNotice] {
        CredentialsNotices.ordered(hasSaveError: saveError, hasLoadError: loadError, leavesCredentialsOut: overLimit)
    }

    @Test("A list that fits the page needs no notice")
    func nothingToSay() {
        #expect(makeNotices().isEmpty)
    }

    @Test("Over the page's limit shows the limit line")
    func limitLine() {
        #expect(makeNotices(overLimit: true) == [.pageLimit])
    }

    @Test("A failed save comes first, then a failed read, then the limit line")
    func order() {
        #expect(makeNotices(saveError: true, loadError: true, overLimit: true) == [.saveError, .loadError, .pageLimit])
        #expect(makeNotices(loadError: true, overLimit: true) == [.loadError, .pageLimit])
    }
}
