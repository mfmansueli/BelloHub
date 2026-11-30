//
//  SegmentedChoiceFormTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// SEG-2 (D124, owner 2026-11-30: the record's sections became a menu at a larger text size): the order in which a
/// segmented choice tries its forms. The first that fits whole wins, so the menu is only the last resort.
@Suite("SegmentedChoiceForm")
struct SegmentedChoiceFormTests {
    @Test("Four options: the segments, then two rows of two, then the menu")
    func fourOptions() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 4, accessibilitySize: false)
            == [.segments, .grid(columns: 2, rows: 2), .menu])
    }

    @Test("Three options: the segments, then two and one, then the menu")
    func threeOptions() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 3, accessibilitySize: false)
            == [.segments, .grid(columns: 2, rows: 2), .menu])
    }

    @Test("Two options: the segments, then one above the other, then the menu")
    func twoOptions() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 2, accessibilitySize: false)
            == [.segments, .grid(columns: 1, rows: 2), .menu])
    }

    @Test("At the accessibility sizes the 13 pt segments never show: one row of large words first, then two rows")
    func accessibilitySizes() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 4, accessibilitySize: true)
            == [.grid(columns: 4, rows: 1), .grid(columns: 2, rows: 2), .menu])
        #expect(SegmentedChoiceForm.candidates(optionCount: 2, accessibilitySize: true)
            == [.grid(columns: 2, rows: 1), .grid(columns: 1, rows: 2), .menu])
    }

    @Test("More than four options keep the menu: a grid of five or more reads as a form, not a switch")
    func longLists() {
        #expect(SegmentedChoiceForm.candidates(optionCount: 5, accessibilitySize: false) == [.segments, .menu])
        #expect(SegmentedChoiceForm.candidates(optionCount: 6, accessibilitySize: true) == [.menu])
    }

    @Test("The grid's container names its shape for the UI tests")
    func gridTag() {
        #expect(SegmentedChoiceForm.grid(columns: 2, rows: 2).gridTag == "grid.2x2")
        #expect(SegmentedChoiceForm.menu.gridTag == nil)
    }
}
