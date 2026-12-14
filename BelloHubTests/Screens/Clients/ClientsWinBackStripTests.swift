//
//  ClientsWinBackStripTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientsWinBackStrip")
struct ClientsWinBackStripTests {
    @Test func theWholeListAndThoseDueToReturnShowTheStrip() {
        #expect(ClientsWinBackStrip.count(filter: .all, isSearching: false, candidates: 3) == 3)
        #expect(ClientsWinBackStrip.count(filter: .dueToReturn, isSearching: false, candidates: 3) == 3)
    }

    @Test func aSearchHidesIt() {
        #expect(ClientsWinBackStrip.count(filter: .all, isSearching: true, candidates: 3) == 0)
        #expect(ClientsWinBackStrip.count(filter: .dueToReturn, isSearching: true, candidates: 3) == 0)
    }

    @Test func anotherFilterHidesIt() {
        let others: [ClientListFilter] = [.toReview, .cancelsOften, .new, .tag(UUID()), .archived]
        for filter in others {
            #expect(ClientsWinBackStrip.count(filter: filter, isSearching: false, candidates: 3) == 0)
        }
    }

    @Test func nobodyAwayHidesIt() {
        #expect(ClientsWinBackStrip.count(filter: .all, isSearching: false, candidates: 0) == 0)
    }
}
