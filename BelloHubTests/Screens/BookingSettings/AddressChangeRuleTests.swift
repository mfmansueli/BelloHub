//
//  AddressChangeRuleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AddressChangeRule")
struct AddressChangeRuleTests {
    @Test("A published page warns before its address changes: online, paused, blocked or taken offline")
    func publishedWarns() {
        for state: PublishState in [.online, .paused(until: nil), .stopped, .blocked(.needsService),
                                    .error(.offline, wasOnline: true), .publishing(wasOnline: true)] {
            let warns = AddressChangeRule.needsWarning(savedSlug: "maria", newSlug: "maria-studio", state: state)
            #expect(warns, "\(state)")
        }
    }

    @Test("No warning before the first publish, for the first address, or for the same address")
    func nothingToWarnAbout() {
        #expect(!AddressChangeRule.needsWarning(savedSlug: "maria", newSlug: "maria-studio", state: .notOnline))
        #expect(!AddressChangeRule.needsWarning(
            savedSlug: "maria", newSlug: "maria-studio", state: .error(.offline, wasOnline: false)
        ))
        #expect(!AddressChangeRule.needsWarning(savedSlug: nil, newSlug: "maria", state: .online))
        #expect(!AddressChangeRule.needsWarning(savedSlug: "maria", newSlug: "maria", state: .online))
    }
}
