//
//  VisitReactionDetailsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitReactionDetails")
struct VisitReactionDetailsTests {
    @Test("With nothing written, What happened opens first")
    func whatFirst() {
        #expect(VisitReactionDetails.firstEmpty(what: "", hasSeverity: false) == .what)
        #expect(VisitReactionDetails.firstEmpty(what: " \n ", hasSeverity: true) == .what)
    }

    @Test("Once she wrote what happened, Severity opens while it is empty")
    func severityNext() {
        #expect(VisitReactionDetails.firstEmpty(what: "Redness", hasSeverity: false) == .severity)
    }

    @Test("With both there, no row opens by itself")
    func noneOpen() {
        #expect(VisitReactionDetails.firstEmpty(what: "Redness\nSwelling", hasSeverity: true) == nil)
    }
}
