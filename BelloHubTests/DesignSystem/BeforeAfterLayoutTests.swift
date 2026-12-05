//
//  BeforeAfterLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The two boxes of a change: side by side while each holds its longest word whole, one above the other when not.
@MainActor
@Suite("BeforeAfterLayout")
struct BeforeAfterLayoutTests {
    private struct Laid {
        let before: CGRect
        let after: CGRect
        let row: CGRect
    }

    private func layOut(
        column: CGFloat, stacks: Bool = false, direction: LayoutDirection = .leftToRight
    ) throws -> Laid {
        let probe = LayoutProbe()
        probe.render(
            BeforeAfterLayout(column: column, arrowSide: 18, stacks: stacks) {
                Text(verbatim: "Oily").frame(maxWidth: .infinity, maxHeight: .infinity).probe("before", in: probe)
                Color.clear
                Text(verbatim: "Dry in the morning and oily at night, after the second week")
                    .frame(maxWidth: .infinity, maxHeight: .infinity).probe("after", in: probe)
            }
            .probe("row", in: probe)
            .environment(\.layoutDirection, direction),
            width: 300
        )
        return Laid(
            before: try #require(probe.frames["before"]), after: try #require(probe.frames["after"]),
            row: try #require(probe.frames["row"])
        )
    }

    @Test("The rule: side by side only while both columns, the arrow and the gaps fit")
    func rule() {
        #expect(!BeforeAfterLayout.isStacked(width: 2 * 100 + 18 + 2 * Spacing.sm, column: 100, arrowSide: 18))
        #expect(BeforeAfterLayout.isStacked(width: 2 * 100 + 17 + 2 * Spacing.sm, column: 100, arrowSide: 18))
    }

    @Test("Side by side the boxes share the width and the height")
    func sideBySide() throws {
        let laid = try layOut(column: 100)
        #expect(laid.after.minX > laid.before.maxX)
        #expect(abs(laid.before.width - laid.after.width) < 0.5)
        #expect(abs(laid.before.height - laid.after.height) < 0.5)
        #expect(abs(laid.after.maxX - laid.row.maxX) < 0.5)
    }

    @Test("Arabic: what it will say is at the left")
    func rightToLeft() throws {
        let laid = try layOut(column: 100, direction: .rightToLeft)
        #expect(laid.after.maxX < laid.before.minX)
    }

    @Test("A word that does not fit, or a control that needs the width, puts one box above the other", arguments: [
        (CGFloat(160), false), (40, true)
    ])
    func stacked(column: CGFloat, stacks: Bool) throws {
        let laid = try layOut(column: column, stacks: stacks)
        #expect(laid.after.minY > laid.before.maxY)
        #expect(abs(laid.before.width - laid.row.width) < 0.5)
        #expect(abs(laid.after.maxY - laid.row.maxY) < 0.5)
    }
}
