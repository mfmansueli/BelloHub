//
//  ChoiceSummaryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("ChoiceSummary")
struct ChoiceSummaryTests {
    @Test("Nothing chosen is none, blanks included")
    func none() {
        #expect(ChoiceSummary.make([]) == .none)
        #expect(ChoiceSummary.make(["  "]) == .none)
    }

    @Test("Up to two names are shown joined with a plus")
    func names() {
        #expect(ChoiceSummary.make(["Brow lamination"]) == .names("Brow lamination"))
        #expect(ChoiceSummary.make(["Brow lamination", "Tint"]) == .names("Brow lamination + Tint"))
    }

    @Test("More than two become a count")
    func count() {
        #expect(ChoiceSummary.make(["VIP", "Bridal", "Sensitive skin"]) == .count(3))
    }
}
