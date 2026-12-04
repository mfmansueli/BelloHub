//
//  BackgroundChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BackgroundChoice")
struct BackgroundChoiceTests {
    @Test("Whoever never opens Appearance keeps the mist")
    func defaultIsTheMist() {
        #expect(BackgroundChoice.standard == .mist)
        #expect(BackgroundChoice.standard.showsMist)
    }

    @Test("Only the mist draws the clouds")
    func plainDrawsNoMist() {
        #expect(!BackgroundChoice.plain.showsMist)
    }

    @Test("The stored values never change once shipped")
    func storedValuesAreStable() {
        #expect(BackgroundChoice.allCases.map(\.rawValue) == ["mist", "plain"])
        #expect(BackgroundChoice(rawValue: "plain") == .plain)
        #expect(BackgroundChoice(rawValue: "unknown") == nil)
    }

    @Test("Each choice has its own title and line")
    func titlesAreDistinct() {
        let titles = BackgroundChoice.allCases.map(\.title.key)
        let details = BackgroundChoice.allCases.map(\.detail.key)
        #expect(Set(titles).count == titles.count)
        #expect(Set(details).count == details.count)
    }
}
