//
//  NoteShowsInLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Decision 6 (D318): the live line under the note for one visit.
@Suite("NoteShowsInLine")
struct NoteShowsInLineTests {
    private let english = Locale(identifier: "en_US")

    @Test("Before a time is chosen it says on the day; then the day itself; both end with only you")
    func dayAndOnlyYou() {
        #expect(NoteShowsInLine.text(day: nil, byClient: false, locale: english)
            == "Shows in: Before you start, on the day. Only you see it.")
        #expect(NoteShowsInLine.text(day: "Thu, Dec 10", byClient: false, locale: english)
            == "Shows in: Before you start, only on Thu, Dec 10. Only you see it.")
    }

    @Test("A note the client wrote on her page does not say only you see it")
    func byClient() {
        #expect(NoteShowsInLine.text(day: "Thu, Dec 10", byClient: true, locale: english)
            == "Shows in: Before you start, only on Thu, Dec 10.")
    }
}
