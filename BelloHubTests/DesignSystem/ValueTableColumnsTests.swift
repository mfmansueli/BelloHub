//
//  ValueTableColumnsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The two columns of a table: side by side while the longest word of each fits whole, one column when not.
@MainActor
@Suite("ValueTableColumns")
struct ValueTableColumnsTests {
    private func columns(_ labels: [String], _ values: [String], size: DynamicTypeSize = .large) -> ValueTableColumns {
        ValueTableColumns(
            labels: labels, values: values, width: 112, labelFont: Typography.meta,
            valueFont: Typography.calloutStrong, dynamicTypeSize: size, legibilityWeight: nil
        )
    }

    @Test("The label column keeps the design's width and grows only for a longer word")
    func labelColumn() {
        #expect(columns(["Allergies"], ["Latex"]).label == 112)
        #expect(columns(["Überempfindlichkeitsreaktionen"], ["Latex"]).label > 112)
    }

    @Test("A width that cannot hold both columns stacks every row, and so do the accessibility sizes")
    func stacking() {
        let short = columns(["Allergies"], ["Latex"])
        #expect(!short.stacks(in: 340, spacing: Spacing.row))
        #expect(short.stacks(in: 140, spacing: Spacing.row))
        #expect(columns(["Allergies"], ["Latex"], size: .accessibility1).stacks(in: 340, spacing: Spacing.row))
    }

    @Test("Side by side the value starts after the label column; stacked it starts under the label")
    func placing() throws {
        let beside = try layOut(ValueTableColumns(label: 112, value: 60, alwaysStacks: false))
        #expect(beside.value.minX == beside.label.minX + 112 + Spacing.row && beside.value.minY < beside.label.maxY)
        let stacked = try layOut(ValueTableColumns(label: 112, value: 60, alwaysStacks: true))
        #expect(stacked.value.minX == stacked.label.minX && stacked.value.minY >= stacked.label.maxY)
    }

    private func layOut(_ columns: ValueTableColumns) throws -> (label: CGRect, value: CGRect) {
        let probe = LayoutProbe()
        probe.render(
            ValueTableLayout(columns: columns) {
                Text(verbatim: "Allergies").probe("label", in: probe)
                Text(verbatim: "Fragrance").probe("value", in: probe)
            },
            width: 300
        )
        return (try #require(probe.frames["label"]), try #require(probe.frames["value"]))
    }
}
