//
//  TypographyTokenMeasureTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The word widths a card uses to keep a long word whole, and the text sizes it tries.
@MainActor
@Suite("TypographyToken measure")
struct TypographyTokenMeasureTests {
    @Test("The widest word decides, not the longest text; no words need no width")
    func widestWord() {
        FontRegistry.registerAll()
        let token = Typography.bodyStrong
        let short = token.widestWord(of: ["Gel", "nails"], at: .large)
        let long = token.widestWord(of: ["Gel", "Feuchtigkeitsbehandlung"], at: .large)
        #expect(short > 0 && long > short)
        #expect(token.widestWord(of: [], at: .large) == 0)
        #expect(long == long.rounded(.up))
    }

    @Test("A larger text size and Bold Text both need more room")
    func growsWithText() {
        FontRegistry.registerAll()
        let token = Typography.bodyStrong
        let words = ["Feuchtigkeitsbehandlung"]
        let normal = token.widestWord(of: words, at: .large)
        #expect(token.widestWord(of: words, at: .accessibility3) > normal)
        #expect(token.widestWord(of: words, at: .large, legibilityWeight: .bold) >= normal)
    }

    @Test("The sizes tried start at hers, only go down, and never repeat", arguments: DynamicTypeSize.allCases)
    func stepsDown(size: DynamicTypeSize) {
        let steps = size.stepsDown
        #expect(steps.first == size)
        #expect(Set(steps).count == steps.count)
        #expect(zip(steps, steps.dropFirst()).allSatisfy { $0 > $1 })
    }
}
