//
//  SegmentedChoiceFormTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// D136 (owner 2026-11-30, IMG_7884, replacing D124's two rows): a switch of two to four options is the system
/// segments while its words fit, otherwise always one row, whose words stop growing at the size where they all fit.
@Suite("SegmentedChoiceForm")
struct SegmentedChoiceFormTests {
    @Test("Two to four options: the segments, then one row; never two rows, never a menu")
    func oneRow() {
        for count in 2...4 {
            #expect(SegmentedChoiceForm.candidates(optionCount: count, accessibilitySize: false)
                == [.segments, .grid(columns: count, rows: 1)])
        }
    }

    @Test("At the accessibility sizes the 13 pt segments never show: only the one row")
    func accessibilitySizes() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 4, accessibilitySize: true) == [.grid(columns: 4, rows: 1)])
        #expect(SegmentedChoiceForm.candidates(optionCount: 2, accessibilitySize: true) == [.grid(columns: 2, rows: 1)])
    }

    @Test("At the glove size of the treatment flow the 44 pt segments never show: only the one row, 56 pt tall")
    func gloveSize() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 3, accessibilitySize: false, gloveSize: true)
            == [.grid(columns: 3, rows: 1)])
    }

    @Test("More than four options keep the menu: a row of five or more reads as a form, not a switch")
    func longLists() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 5, accessibilitySize: false) == [.segments, .menu])
        #expect(SegmentedChoiceForm.candidates(optionCount: 6, accessibilitySize: true) == [.menu])
    }

    @Test("The row tries her own text size first, then each smaller one, down to the smallest")
    func textSizes() {
        let sizes = SegmentedChoiceForm.textSizes(upTo: .accessibility3)
        #expect(sizes.first == .accessibility3)
        #expect(sizes.last == .xSmall)
        #expect(sizes == sizes.sorted(by: >))
        #expect(SegmentedChoiceForm.textSizes(upTo: .xSmall) == [.xSmall])
    }

    @Test("The row's tries: one line at every size from hers down, then the two-line last resort, each unique")
    func rowTries() {
        let tries = SegmentedChoiceForm.rowTries(upTo: .large, hasPhrases: true)
        let sizes = SegmentedChoiceForm.textSizes(upTo: .large)
        #expect(tries.count == sizes.count + 1)
        #expect(Set(tries).count == tries.count, "ViewThatFits needs one id per child")
        #expect(tries.dropLast().allSatisfy { !$0.wrapsBetweenWords })
        #expect(tries.last == .init(textSize: .large, wrapsBetweenWords: true))
        // Past the standard sizes the two lines hold at the largest of them.
        let largest = SegmentedChoiceForm.rowTries(upTo: .accessibility5, hasPhrases: true).last
        #expect(largest == .init(textSize: .xxxLarge, wrapsBetweenWords: true))
    }

    @Test("Single words cannot break, so their last resort is the smallest size, where the longest shrinks whole")
    func singleWordLastResort() {
        for size in [DynamicTypeSize.large, .accessibility3] {
            let last = SegmentedChoiceForm.rowTries(upTo: size, hasPhrases: false).last
            #expect(last == .init(textSize: .xSmall, wrapsBetweenWords: true))
        }
    }

    @Test("The grid's container names its shape for the UI tests")
    func gridTag() {
        #expect(SegmentedChoiceForm.grid(columns: 4, rows: 1).gridTag == "grid.4x1")
        #expect(SegmentedChoiceForm.menu.gridTag == nil)
    }
}
