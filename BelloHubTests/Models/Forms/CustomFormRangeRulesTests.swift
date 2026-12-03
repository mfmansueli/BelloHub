//
//  CustomFormRangeRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CustomFormRules, ranges")
struct CustomFormRangeRulesTests {
    @Test("Ranges are valid from 0, each after the one before, within the limit")
    func rangeValidity() {
        #expect(CustomFormRules.rangesAreValid(makeRanges([0])))
        #expect(CustomFormRules.rangesAreValid(makeRanges([0, 4, 8])))
        #expect(!CustomFormRules.rangesAreValid([]))
        #expect(!CustomFormRules.rangesAreValid(makeRanges([1, 4])))
        #expect(!CustomFormRules.rangesAreValid(makeRanges([0, 4, 4])))
        #expect(!CustomFormRules.rangesAreValid(makeRanges([0, 6, 4])))
        #expect(!CustomFormRules.rangesAreValid(makeRanges(Array(0...CustomFormRules.maxRanges))))
    }

    @Test("A new range starts halfway to the most the answers reach, at least one point after the last")
    func addRange() {
        #expect(CustomFormRules.addingRange(to: makeRanges([0]), maxPoints: 8).map(\.start) == [0, 4])
        #expect(CustomFormRules.addingRange(to: makeRanges([0, 4]), maxPoints: 8).map(\.start) == [0, 4, 6])
        #expect(CustomFormRules.addingRange(to: makeRanges([0, 8]), maxPoints: 8).map(\.start) == [0, 8, 9])
        #expect(CustomFormRules.addingRange(to: [], maxPoints: 3).map(\.start) == [0])
        let full = makeRanges(Array(0..<CustomFormRules.maxRanges))
        #expect(CustomFormRules.addingRange(to: full, maxPoints: 99) == full)
    }

    @Test("A start moves only between its neighbours, and the first always starts at 0")
    func moveStart() {
        let ranges = makeRanges([0, 4, 8])
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: 1, in: ranges).map(\.start) == [0, 5, 8])
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: -3, in: ranges).map(\.start) == [0, 1, 8])
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: -4, in: ranges) == ranges)
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: 4, in: ranges) == ranges)
        #expect(CustomFormRules.movingStart(ofRangeAt: 2, by: 50, in: ranges).map(\.start) == [0, 4, 58])
        #expect(CustomFormRules.movingStart(ofRangeAt: 0, by: 1, in: ranges) == ranges)
        #expect(!CustomFormRules.canMoveStart(ofRangeAt: 1, by: -4, in: ranges))
        #expect(CustomFormRules.canMoveStart(ofRangeAt: 2, by: -3, in: ranges))
    }

    @Test("The first range's stepper moves where it ends; every other moves where it starts")
    func movableStart() {
        let ranges = makeRanges([0, 4, 8])
        #expect([0, 1, 2].map(CustomFormRules.movableStart) == [1, 1, 2])
        let first = CustomFormRules.movableStart(ofRangeAt: 0)
        #expect(CustomFormRules.movingStart(ofRangeAt: first, by: 1, in: ranges).map(\.start) == [0, 5, 8])
    }

    @Test("Deleting a range gives its points to its neighbour; the last range stays")
    func removeRange() {
        let ranges = makeRanges([0, 4, 8])
        #expect(CustomFormRules.removingRange(at: 0, from: ranges).map(\.start) == [0, 8])
        #expect(CustomFormRules.removingRange(at: 0, from: ranges).map(\.name) == ["R2", "R3"])
        #expect(CustomFormRules.removingRange(at: 2, from: ranges).map(\.start) == [0, 4])
        #expect(CustomFormRules.removingRange(at: 0, from: makeRanges([0])) == makeRanges([0]))
    }
}
