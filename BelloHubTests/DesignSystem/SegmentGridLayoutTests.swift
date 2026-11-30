//
//  SegmentGridLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// SEG-2 (D124): the segment grid's rule. Two rows of equal cells (2 x 2 for four options, 2 + 1 for three, one above
/// the other for two), each cell as wide as the widest cell's ideal width, so a word never shares a cell it does not
/// fit.
@Suite("SegmentGridLayout")
struct SegmentGridLayoutTests {
    @Test("Two rows: 2 x 2 for four options, 2 + 1 for three, one above the other for two")
    func twoRows() {
        #expect(SegmentGridLayout.columnsForTwoRows(count: 4) == 2)
        #expect(SegmentGridLayout.columnsForTwoRows(count: 3) == 2)
        #expect(SegmentGridLayout.columnsForTwoRows(count: 2) == 1)
        #expect(SegmentGridLayout.columnsForTwoRows(count: 0) == 1)
        #expect(SegmentGridLayout.rows(count: 4, columns: 2) == 2)
        #expect(SegmentGridLayout.rows(count: 3, columns: 2) == 2)
        #expect(SegmentGridLayout.rows(count: 2, columns: 1) == 2)
        #expect(SegmentGridLayout.rows(count: 3, columns: 0) == 0)
    }

    @Test("Options fill the rows from the leading edge, in order")
    func positions() {
        let spots = (0..<4).map { SegmentGridLayout.position(of: $0, columns: 2) }
        #expect(spots.map(\.row) == [0, 0, 1, 1])
        #expect(spots.map(\.column) == [0, 1, 0, 1])
        let third = SegmentGridLayout.position(of: 2, columns: 2)
        #expect(third.row == 1 && third.column == 0, "the third of three starts the second row")
    }

    @Test("The widest cell decides, with the gaps between the columns")
    func requiredWidth() {
        let gap = Spacing.xxs
        #expect(SegmentGridLayout.requiredWidth(cellWidths: [40, 90, 60], columns: 2, spacing: gap) == 2 * 90 + gap)
        #expect(SegmentGridLayout.requiredWidth(cellWidths: [40, 90.2], columns: 2, spacing: gap) == 2 * 91 + gap,
                "widths round up")
        #expect(SegmentGridLayout.requiredWidth(cellWidths: [], columns: 2, spacing: gap) == 0)
        #expect(SegmentGridLayout.fits(cellWidths: [40, 90], columns: 2, spacing: gap, in: 2 * 90 + gap))
        #expect(!SegmentGridLayout.fits(cellWidths: [40, 90], columns: 2, spacing: gap, in: 2 * 90 + gap - 1))
        #expect(SegmentGridLayout.fits(cellWidths: [900], columns: 2, spacing: gap, in: nil))
    }

    @Test("A cell gets an equal share of the width after the gaps")
    func cellWidth() {
        #expect(SegmentGridLayout.cellWidth(in: 202, columns: 2, spacing: 2) == 100)
        #expect(SegmentGridLayout.cellWidth(in: 100, columns: 1, spacing: 2) == 100)
        #expect(SegmentGridLayout.cellWidth(in: 1, columns: 2, spacing: 4) == 0)
    }
}
