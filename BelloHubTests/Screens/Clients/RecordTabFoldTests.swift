//
//  RecordTabFoldTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

/// D175: every tab of the record is at least one page under the parked picker, so a tap on any tab parks the picker at
/// the same place.
@Suite("RecordTabFold")
struct RecordTabFoldTests {
    private let picker: CGFloat = 44
    private let spacing: CGFloat = 16
    private let padding: CGFloat = 32

    private func minHeight(page: CGFloat, picker: CGFloat? = nil) -> CGFloat {
        RecordTabFold.tabMinHeight(
            visibleHeight: page, pickerHeight: picker ?? self.picker, spacing: spacing, bottomPadding: padding
        )
    }

    @Test("The page is the scroll view's full height less the navigation bar and the tab bar")
    func visibleHeight() {
        // An iPhone 17 in the simulator: the scroll view is 874 pt under bars of 116 and 83.
        #expect(RecordTabFold.visibleHeight(scrollHeight: 874, topInset: 116, bottomInset: 83) == 675)
        #expect(RecordTabFold.visibleHeight(scrollHeight: 100, topInset: 80, bottomInset: 60) == 0)
    }

    @Test("Under the parked picker, the shortest tab and what surrounds it fill at least one page")
    func fillsOnePage() {
        for page in [500.0, 675, 932] as [CGFloat] {
            let tab = minHeight(page: page)
            #expect(picker + spacing + tab + padding == page)
        }
    }

    @Test("A taller picker (a long language, the larger text sizes) leaves a shorter tab, never a jump")
    func tallerPicker() {
        let usual = minHeight(page: 675)
        let tall = minHeight(page: 675, picker: 88)
        #expect(usual - tall == 44)
        #expect(88 + spacing + tall + padding == 675)
    }

    @Test("The same page gives every tab the same least height")
    func sameForEveryTab() {
        let heights = ClientRecordSection.allCases.map { _ in minHeight(page: 675) }
        #expect(Set(heights).count == 1)
    }

    @Test("Before the page is measured, no least height")
    func neverNegative() {
        #expect(minHeight(page: 0) == 0)
        #expect(minHeight(page: 60) == 0)
    }

    @Test("The parked picker's top sits the gap under the bar: share × (page − picker) is the gap")
    func parkShare() {
        let share = RecordTabFold.parkShare(gap: 16, visibleHeight: 675, pickerHeight: 31)
        #expect(abs(share * (675 - 31) - 16) < 0.001)
        #expect(RecordTabFold.parkShare(gap: 0, visibleHeight: 675, pickerHeight: 31) == 0)
    }

    @Test("Before the page is measured the anchor is the top, and it never leaves the page")
    func parkShareBounds() {
        #expect(RecordTabFold.parkShare(gap: 16, visibleHeight: 0, pickerHeight: 31) == 0)
        #expect(RecordTabFold.parkShare(gap: 900, visibleHeight: 675, pickerHeight: 31) == 1)
    }
}
