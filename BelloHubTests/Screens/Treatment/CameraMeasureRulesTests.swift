//
//  CameraMeasureRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The three rules of what the iPhone measures while she frames: level, light and a steady hand (D143g).
@Suite("Camera measure rules")
struct CameraMeasureRulesTests {
    // MARK: - Level

    @Test("Straight within a degree, and the line turns against the lean")
    func level() {
        #expect(LevelRules.state(roll: 0.9, previous: .hidden) == .level)
        #expect(LevelRules.state(roll: -0.9, previous: .hidden) == .level)
        #expect(LevelRules.state(roll: 7, previous: .hidden) == .tilted(-7))
        #expect(LevelRules.state(roll: -7, previous: .level) == .tilted(7))
    }

    @Test("At the edge the line does not flicker: it stops being level only past the wider limit")
    func levelHysteresis() {
        #expect(LevelRules.state(roll: 1.5, previous: .level) == .level)
        #expect(LevelRules.state(roll: 1.5, previous: .tilted(-3)) == .tilted(-1.5))
        #expect(LevelRules.state(roll: 2.1, previous: .level) == .tilted(-2.1))
    }

    @Test("Leaning a lot, or pointing at the floor, there is no line")
    func hidden() {
        #expect(LevelRules.state(roll: 21, previous: .level) == .hidden)
        #expect(LevelRules.state(roll: nil, previous: .level) == .hidden)
    }

    @Test("The lean comes from gravity: upright 0, clockwise positive, flat unknown")
    func roll() throws {
        #expect(abs(try #require(PhoneMotionHandle.roll(gravityX: 0, gravityY: -1))) < 0.001)
        #expect(abs(try #require(PhoneMotionHandle.roll(gravityX: 0.5, gravityY: -0.866)) - 30) < 0.1)
        #expect(abs(try #require(PhoneMotionHandle.roll(gravityX: -0.5, gravityY: -0.866)) + 30) < 0.1)
        #expect(PhoneMotionHandle.roll(gravityX: 0.1, gravityY: -0.1) == nil)
    }

    // MARK: - Light

    @Test("Low light starts under one limit and ends over a higher one")
    func lowLight() {
        #expect(LowLightRules.isLow(brightness: 3.4, wasLow: false))
        #expect(!LowLightRules.isLow(brightness: 4, wasLow: false))
        #expect(LowLightRules.isLow(brightness: 4, wasLow: true))
        #expect(!LowLightRules.isLow(brightness: 4.6, wasLow: true))
    }

    @Test("With no measure nothing changes")
    func unknownLight() {
        #expect(LowLightRules.isLow(brightness: nil, wasLow: true))
        #expect(!LowLightRules.isLow(brightness: nil, wasLow: false))
    }

    // MARK: - Steady

    @Test("A still hand, or an iPhone that cannot tell, is steady")
    func steady() {
        #expect(SteadyRules.isSteady(rotationRate: 0.1))
        #expect(SteadyRules.isSteady(rotationRate: nil))
        #expect(!SteadyRules.isSteady(rotationRate: 0.5))
    }
}
