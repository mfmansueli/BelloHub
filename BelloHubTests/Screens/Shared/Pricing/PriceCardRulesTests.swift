//
//  PriceCardRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PriceCardRules")
struct PriceCardRulesTests {
    @Test("A shown price reads as her page reads it")
    func shownPrice() {
        #expect(PriceCardRules.line(amount: 60, display: .show, isNew: false) == .sees(.exact(60)))
        #expect(PriceCardRules.line(amount: 60, display: .startingFrom, isNew: false) == .sees(.startingFrom(60)))
    }

    @Test("Something new with no value says it appears once typed; saved, it says the page leaves it out")
    func missingValue() {
        #expect(PriceCardRules.line(amount: nil, display: .show, isNew: true) == .appearsWhenTyped)
        #expect(PriceCardRules.line(amount: nil, display: .startingFrom, isNew: false) == .offUntilValue)
        #expect(PriceCardRules.showsMissingChip(amount: nil, display: .show, isNew: false))
        #expect(!PriceCardRules.showsMissingChip(amount: nil, display: .show, isNew: true))
    }

    @Test("On request and Don't show never need a value and never send it")
    func justForYou() {
        #expect(PriceCardRules.line(amount: 80, display: .onRequest, isNew: false) == .sees(.onRequest))
        #expect(PriceCardRules.line(amount: 80, display: .hide, isNew: false) == .sees(.hidden))
        #expect(PriceCardRules.line(amount: nil, display: .hide, isNew: false) == .sees(.hidden))
        #expect(!PriceCardRules.showsMissingChip(amount: nil, display: .onRequest, isNew: false))
        #expect(PriceCardRules.isJustForYou(.onRequest) && PriceCardRules.isJustForYou(.hide))
        #expect(!PriceCardRules.isJustForYou(.show) && !PriceCardRules.isJustForYou(.startingFrom))
    }

    @Test("The line changes with the mode, for the same value")
    func lineFollowsTheMode() {
        let lines = PriceDisplay.allCases.map { PriceCardRules.line(amount: 50, display: $0, isNew: false) }
        #expect(Set(lines.map { "\($0)" }).count == PriceDisplay.allCases.count)
    }

    @Test("With options the value is the cheapest and the page reads From; Show price is not offered")
    func options() {
        #expect(PriceCardRules.line(amount: 40, display: .show, hasOptions: true, isNew: false)
            == .sees(.startingFrom(40)))
        #expect(PriceCardRules.modes(PriceDisplay.allCases, hasOptions: true) == [.startingFrom, .onRequest, .hide])
        #expect(PriceCardRules.modes(PriceDisplay.allCases, hasOptions: false) == PriceDisplay.allCases)
        #expect(PriceCardRules.shownMode(.show, hasOptions: true) == .startingFrom)
        #expect(PriceCardRules.shownMode(.show, hasOptions: false) == .show)
        #expect(PriceCardRules.shownMode(.hide, hasOptions: true) == .hide)
    }
}
