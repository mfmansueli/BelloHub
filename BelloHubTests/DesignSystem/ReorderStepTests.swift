//
//  ReorderStepTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Reorder without dragging (WCAG 2.5.7): Move up, Move down and Move to top in every reorderable list.
@Suite("ReorderStep")
struct ReorderStepTests {
    private let names = ["Brows", "Lashes", "Facial", "Nails"]

    private func applying(_ step: ReorderStep, at index: Int, to list: [String]) -> [String] {
        guard let destination = step.destination(from: index, count: list.count) else { return list }
        return list.movingElements(at: IndexSet(integer: index), to: destination)
    }

    @Test("Move up and Move to top do nothing at the first row")
    func firstRowStaysPut() {
        #expect(ReorderStep.up.destination(from: 0, count: 4) == nil)
        #expect(ReorderStep.toTop.destination(from: 0, count: 4) == nil)
        #expect(ReorderStep.available(at: 0, count: 4) == [.down])
    }

    @Test("Move down does nothing at the last row")
    func lastRowStaysPut() {
        #expect(ReorderStep.down.destination(from: 3, count: 4) == nil)
        #expect(ReorderStep.available(at: 3, count: 4) == [.up, .toTop])
    }

    @Test("Move up swaps a row with the one above it")
    func moveUp() {
        #expect(applying(.up, at: 2, to: names) == ["Brows", "Facial", "Lashes", "Nails"])
    }

    @Test("Move down swaps a row with the one below it, under the onMove contract")
    func moveDown() {
        #expect(applying(.down, at: 0, to: names) == ["Lashes", "Brows", "Facial", "Nails"])
        #expect(applying(.down, at: 2, to: names) == ["Brows", "Lashes", "Nails", "Facial"])
    }

    @Test("Move to top puts the row first and keeps the others in order")
    func moveToTop() {
        #expect(applying(.toTop, at: 3, to: names) == ["Nails", "Brows", "Lashes", "Facial"])
    }

    @Test("Move to top is not offered on the second row, where it would repeat Move up")
    func toTopNeedsTwoRowsAbove() {
        #expect(ReorderStep.toTop.destination(from: 1, count: 4) == nil)
        #expect(ReorderStep.available(at: 1, count: 4) == [.up, .down])
    }

    @Test("A single row, an empty list or an index outside the list offers nothing")
    func nothingToMove() {
        #expect(ReorderStep.available(at: 0, count: 1).isEmpty)
        #expect(ReorderStep.available(at: 0, count: 0).isEmpty)
        #expect(ReorderStep.available(at: 5, count: 4).isEmpty)
        #expect(ReorderStep.menuSteps(count: 1).isEmpty)
    }

    @Test("The menu keeps its shape: up and down from two rows, to top from three")
    func menuSteps() {
        #expect(ReorderStep.menuSteps(count: 2) == [.up, .down])
        #expect(ReorderStep.menuSteps(count: 3) == [.up, .down, .toTop])
    }

    @Test("Every step that moves keeps every row: nothing lost, nothing doubled", arguments: 0..<4)
    func keepsEveryRow(index: Int) {
        for step in ReorderStep.allCases {
            #expect(applying(step, at: index, to: names).sorted() == names.sorted())
        }
    }
}
